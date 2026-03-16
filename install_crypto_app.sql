-- ============================================================
-- CRYPTO DASHBOARD - Oracle APEX Application Script
-- API: CoinGecko (Free, no API key required)
-- Autor: Carlos Cortez Menjivar
-- ============================================================

-- Create Table and Procedure

BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE crypto_cache';
EXCEPTION WHEN OTHERS THEN NULL;
END;

-- Table to save data
CREATE TABLE crypto_cache (
  id            VARCHAR2(50)   PRIMARY KEY,
  symbol        VARCHAR2(20),
  name          VARCHAR2(100),
  current_price NUMBER(20,8),
  price_change  NUMBER(10,4),
  market_cap    NUMBER(30,2),
  volume_24h    NUMBER(30,2),
  image_url     VARCHAR2(500),
  last_updated  TIMESTAMP DEFAULT SYSTIMESTAMP
);


-- Procedure to call CoinGecko API
CREATE OR REPLACE PROCEDURE refresh_crypto_data AS
  l_url         VARCHAR2(500);
  l_response    CLOB;
  l_json        CLOB;
BEGIN
  l_url := 'https://api.coingecko.com/api/v3/coins/markets'
         || '?vs_currency=usd'
         || '&order=market_cap_desc'
         || '&per_page=20'
         || '&page=1'
         || '&sparkline=false'
         || '&price_change_percentage=24h';

  l_response := apex_web_service.make_rest_request(
    p_url         => l_url,
    p_http_method => 'GET'
  );


  -- Clean before
  DELETE FROM crypto_cache;

  -- Insert each coin from JSON array
  FOR i IN 1..20 LOOP
    BEGIN
      INSERT INTO crypto_cache (
        id, symbol, name, current_price,
        price_change, market_cap, volume_24h, image_url, last_updated
      ) VALUES (
        apex_json.get_varchar2(p_path => '[%d].id',            p0 => i),
        UPPER(apex_json.get_varchar2(p_path => '[%d].symbol',  p0 => i)),
        apex_json.get_varchar2(p_path => '[%d].name',          p0 => i),
        apex_json.get_number  (p_path => '[%d].current_price', p0 => i),
        apex_json.get_number  (p_path => '[%d].price_change_percentage_24h', p0 => i),
        apex_json.get_number  (p_path => '[%d].market_cap',    p0 => i),
        apex_json.get_number  (p_path => '[%d].total_volume',  p0 => i),
        apex_json.get_varchar2(p_path => '[%d].image',         p0 => i),
        SYSTIMESTAMP
      );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
  END LOOP;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END refresh_crypto_data;

