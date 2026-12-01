// Estados de Dev_Request__c compartidos por ticketPanel, devRequestBanner, ticketResolution y ayenticAdminPanel.
// Mismos valores API que TicketEstado (Apex). Las clases c-pill_* están en c/ayenticStyles.
export const RESPUESTA_PROPUESTA = 'Answer Proposed';
export const RESUELTO = 'Done';

export const ESTADOS = [
    { value: 'New', label: 'Recibido', pill: 'c-pill c-pill_new' },
    { value: 'In Progress', label: 'En revisión', pill: 'c-pill c-pill_review' },
    { value: RESPUESTA_PROPUESTA, label: 'Respuesta propuesta', pill: 'c-pill c-pill_answer' },
    { value: 'PR Open', label: 'En desarrollo', pill: 'c-pill c-pill_dev' },
    { value: 'Deployed (DEV)', label: 'En pruebas', pill: 'c-pill c-pill_test' },
    { value: 'Promoted (UAT)', label: 'Validando', pill: 'c-pill c-pill_test' },
    { value: RESUELTO, label: 'Resuelto', pill: 'c-pill c-pill_done' }
];

export function estado(value) {
    return ESTADOS.find((e) => e.value === value) || { value, label: value || '', pill: 'c-pill c-pill_new' };
}

export function tipoTicket(value) {
    return value === 'Mejora'
        ? { label: 'Propuesta de mejora', icon: 'utility:magicwand', css: 'c-type-icon c-type-icon_mejora' }
        : { label: 'Incidencia', icon: 'utility:bug', css: 'c-type-icon c-type-icon_incidencia' };
}

export function mensajeError(e, porDefecto) {
    return (e && e.body && e.body.message) || porDefecto;
}
