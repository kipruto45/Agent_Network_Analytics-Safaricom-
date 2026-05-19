{{
  config(
    materialized = 'view',
    tags = ['staging']
  )
}}

\--  stg_agents.sql
\--  One clean, readable view over the raw PostGIS ``agents`` table.
\--  Applies safe type coercion and drops rows missing a valid geometry.

SELECT
    agent_id
  , agent_name
  , county
  , ward
  , CASE
      WHEN transactions >= 0
      THEN transactions
      ELSE 0
    END                                   AS transactions
  , CASE
      WHEN total_transaction_amount >= 0
      THEN total_transaction_amount
      ELSE 0.0
    END                                   AS total_transaction_amount
  , CASE
      WHEN float_balance >= 0
      THEN float_balance
      ELSE 0.0
    END                                   AS float_balance
  , geom
  , ST_X(geom)::numeric(12, 6)           AS longitude
  , ST_Y(geom)::numeric(12, 6)           AS latitude
FROM {{ ref('raw_agents') }}

WHERE geom IS NOT NULL
