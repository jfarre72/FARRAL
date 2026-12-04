-- =====================================================================
-- FARRALAPP - Migración V49 (Recupero de IVA / IIBB en egresos)
-- Ejecutar en Supabase: SQL Editor -> New query -> pegar y RUN
-- Incremental e idempotente.
-- =====================================================================

-- Un egreso cargado por el TOTAL de la factura (neto gravado + IVA +
-- percepción IIBB) puede recuperar parte del IVA y/o de la percepción de IIBB.
-- Lo recuperado no es costo de obra: tanto la caja como el gasto imputado a la
-- etapa / concepto toman el NETO = monto − (IVA recuperado + IIBB recuperado)
-- (se considera descontado al momento del pago). monto sigue guardando el
-- total de la factura.
--
--   iva_recupera      -> el egreso recupera impuestos (IVA y/o IIBB)
--   iva_alicuota      -> alícuota del IVA incluido en el monto (21, 10.5, 27)
--   iva_recupero_pct  -> % de ese IVA que se recupera (ej. 40)
--   iva_recuperado    -> IVA recuperado calculado, en la moneda del egreso
--   iibb_alicuota     -> alícuota de la percepción de IIBB (ej. 2.5)
--   iibb_recupero_pct -> % de la percepción que se recupera (ej. 30)
--   iibb_recuperado   -> IIBB recuperado calculado
--
--   neto gravado = monto / (1 + alícuota IVA + alícuota IIBB)
--   recuperado   = neto gravado × alícuota × % recupero (de cada impuesto)
alter table public.movimientos_caja
  add column if not exists iva_recupera     boolean not null default false,
  add column if not exists iva_alicuota     numeric(5,2),
  add column if not exists iva_recupero_pct numeric(5,2),
  add column if not exists iva_recuperado   numeric(16,2),
  add column if not exists iibb_alicuota     numeric(5,2),
  add column if not exists iibb_recupero_pct numeric(5,2),
  add column if not exists iibb_recuperado   numeric(16,2);
