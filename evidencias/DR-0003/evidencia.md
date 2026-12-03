### DR-0003 · Vencen en 90 días con suspendidas

`dev` · tramitadora · 2026-12-02 · `744931d` · **PASS**

**Historial:** 1.er intento de despliegue → FAIL: `Poliza__c.Vencen_en_90_dias: Value too long for field: Name maximum length is:40` (label de 47 caracteres). Arreglo (salesforce-admin, commit `744931d`): label «Vencen en 90 días (vigor y suspendidas)» (39). Segundo despliegue correcto y prueba final PASS.

**1. La vista se llama «Vencen en 90 días (vigor y suspendidas)» (≤40)** · UI · ✅

![Selector de vistas](tramitadora-selector-vista.png)

**2. POL-000027 (Suspendida, vence 10/12/2026) aparece** · UI · ✅

![Vista con 107 elementos y POL-000027](tramitadora-vista-107-con-POL-000027.png)

**3. Columna Estado; En vigor + Suspendida (94 + 13 = 107 elementos)** · UI · ✅

**4. No aparecen Anuladas ni Vencidas** · UI · ✅ (recorridas las 107 filas: 0 Anuladas, 0 Vencidas; POL-000049/019/029 ausentes)
