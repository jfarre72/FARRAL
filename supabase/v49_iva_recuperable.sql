-- =====================================================================
-- FARRALAPP - Migración V49 (Recupero de IVA en egresos)
-- Ejecutar en Supabase: SQL Editor -> New query -> pegar y RUN
-- Incremental e idempotente.
-- =====================================================================

-- Un egreso pagado CON IVA incluido puede recuperar parte de ese IVA
-- (crédito fiscal). El IVA recuperado no es costo de obra: tanto la caja
-- como el gasto imputado a la etapa / concepto toman el NETO
-- = monto − IVA recuperado (se considera descontado al momento del pago).
-- monto sigue guardando el total de la factura con IVA.
--
--   iva_recupera      -> el egreso recupera IVA
--   iva_alicuota      -> alícuota del IVA incluido en el monto (21, 10.5, 27)
--   iva_recupero_pct  -> % de ese IVA que se recupera (ej. 40)
--   iva_recuperado    -> IVA recuperado calculado, en la moneda del egreso
--                        = (monto − monto / (1 + alícuota)) × %recupero
alter table public.movimientos_caja
  add column if not exists iva_recupera     boolean not null default false,
  add column if not exists iva_alicuota     numeric(5,2),
  add column if not exists iva_recupero_pct numeric(5,2),
  add column if not exists iva_recuperado   numeric(16,2);
