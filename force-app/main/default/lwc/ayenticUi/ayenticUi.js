// Estados de Dev_Request__c compartidos por ticketPanel, devRequestBanner, ticketResolution y ayenticAdminPanel.
// Mismos valores API que TicketEstado (Apex). Las clases c-badge_* están en c/ayenticStyles.
import { loadStyle } from 'lightning/platformResourceLoader';
import MONTSERRAT from '@salesforce/resourceUrl/Montserrat';
import AYESA_LOGO from '@salesforce/resourceUrl/AyesaLogo';

// Logos oficiales de Ayesa Digital (recurso estático AyesaLogo): logotipo horizontal y símbolo de la flor
export const LOGO_AYESA = `${AYESA_LOGO}/ayesa-digital.png`;
export const LOGO_FLOR = `${AYESA_LOGO}/ayesa-flor.png`;

export const RESPUESTA_PROPUESTA = 'Answer Proposed';
export const EN_DESARROLLO = 'PR Open';
export const RESUELTO = 'Done';

export const ESTADOS = [
    { value: 'New', label: 'Recibido', badge: 'c-badge c-badge_new' },
    { value: 'In Progress', label: 'En revisión', badge: 'c-badge c-badge_review' },
    { value: RESPUESTA_PROPUESTA, label: 'Respuesta propuesta', badge: 'c-badge c-badge_answer' },
    { value: EN_DESARROLLO, label: 'En desarrollo', badge: 'c-badge c-badge_dev' },
    { value: 'Deployed (DEV)', label: 'En pruebas', badge: 'c-badge c-badge_test' },
    { value: 'Promoted (UAT)', label: 'Validando', badge: 'c-badge c-badge_test' },
    { value: RESUELTO, label: 'Resuelto', badge: 'c-badge c-badge_done' }
];

// "En desarrollo" en filtros y KPIs: PR abierta, pruebas en DEV y validación en UAT
export const FASE_DESARROLLO = [EN_DESARROLLO, 'Deployed (DEV)', 'Promoted (UAT)'];

export function estado(value) {
    return ESTADOS.find((e) => e.value === value) || { value, label: value || '', badge: 'c-badge c-badge_new' };
}

export function tipoTicket(value) {
    return value === 'Mejora' ? { label: 'Mejora', largo: 'Propuesta de mejora' } : { label: 'Incidencia', largo: 'Incidencia' };
}

export function mensajeError(e, porDefecto) {
    return (e && e.body && e.body.message) || porDefecto;
}

// Fuente Montserrat del tema daisyUI Ayesa (recurso estático Montserrat, OFL). loadStyle no carga dos veces la
// misma URL; si falla, queda la pila de respaldo de c/ayenticStyles (system-ui).
export function cargarFuente(cmp) {
    loadStyle(cmp, `${MONTSERRAT}/montserrat.css`).catch(() => {});
}
