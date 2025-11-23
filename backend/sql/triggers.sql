USE worldwide_trade_db;
CREATE TABLE IF NOT EXISTS tariff_audit (
  audit_id INT AUTO_INCREMENT PRIMARY KEY,
  tariff_id INT,
  old_rate DECIMAL(10,4),
  new_rate DECIMAL(10,4),
  action_type VARCHAR(10),
  changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

DROP TRIGGER IF EXISTS trg_validate_tariff_rate $$
CREATE TRIGGER trg_validate_tariff_rate
BEFORE INSERT ON tariff FOR EACH ROW
BEGIN
  IF NEW.tariff_rate < 0 OR NEW.tariff_rate > 1000 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tariff rate out of range';
  END IF;
END $$

DROP TRIGGER IF EXISTS trg_tariff_insert_audit $$
CREATE TRIGGER trg_tariff_insert_audit
AFTER INSERT ON tariff FOR EACH ROW
BEGIN
  INSERT INTO tariff_audit(tariff_id, new_rate, action_type)
  VALUES (NEW.tariff_id, NEW.tariff_rate, 'INSERT');
END $$

DROP TRIGGER IF EXISTS trg_tariff_update_audit $$
CREATE TRIGGER trg_tariff_update_audit
AFTER UPDATE ON tariff FOR EACH ROW
BEGIN
  INSERT INTO tariff_audit(tariff_id, old_rate, new_rate, action_type)
  VALUES (NEW.tariff_id, OLD.tariff_rate, NEW.tariff_rate, 'UPDATE');
END $$

DROP TRIGGER IF EXISTS trg_prevent_country_delete $$
CREATE TRIGGER trg_prevent_country_delete
BEFORE DELETE ON country FOR EACH ROW
BEGIN
  DECLARE v_exists INT;
  SELECT COUNT(*) INTO v_exists FROM tariff WHERE imposing_country_id = OLD.country_id;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete country referenced in tariff table';
  END IF;

  SELECT COUNT(*) INTO v_exists FROM trade_flow WHERE exporting_country_id = OLD.country_id OR importing_country_id = OLD.country_id;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete country referenced in trade flow table';
  END IF;
END $$

DELIMITER ;
