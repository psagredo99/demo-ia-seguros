import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import conversar from '@salesforce/apex/ClaudeChatController.conversar';
import getMarca from '@salesforce/apex/ClaudeChatController.marca';
import AYESA_LOGO from '@salesforce/resourceUrl/AyesaLogo';

// Pasos máximos (llamadas a la API) por pregunta: cada paso es una transacción Apex con un único callout
const MAX_PASOS = 8;
const MAX_CHARS = 4000;

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const clean = (s) => s.replace(/[`*]/g, '');
const tag = (kind, label, title) => `<span class="c-tag c-tag_${kind}" title="${title}">${label}</span>`;
const FUENTES = {
    REG: ['reg', 'Registros'],
    CONF: ['conf', 'Configuración'],
    CODE: ['code', 'Código']
};

// Enlaces a registros [REC:<Id>:<etiqueta>] y etiquetas de fuente [REG] [CONF] [CODE] (detalle opcional tras ':', en el tooltip).
// El texto llega ya escapado.
function tags(s) {
    return s
        .replace(/\[REC:([A-Za-z0-9]{15,18}):([^\]]*)\]/g, (m, id, label) => `<a href="#" class="c-rec" data-rec="${id}" title="Abrir el registro en Salesforce">${label}</a>`)
        .replace(/\[(REG|CONF|CODE)(?::([^\]]*))?\]/g, (m, k, detalle) => tag(FUENTES[k][0], FUENTES[k][1], detalle ? clean(detalle) : FUENTES[k][1]));
}
// Texto legible (#fff o #181818) sobre un color #RRGGBB, por luminancia relativa
function textoSobre(hex) {
    const c = /^#([0-9a-f]{6})$/i.exec(hex || '');
    if (!c) return '#ffffff';
    const [r, g, b] = [0, 2, 4].map((i) => {
        const v = parseInt(c[1].substr(i, 2), 16) / 255;
        return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
    });
    return 0.2126 * r + 0.7152 * g + 0.0722 * b > 0.179 ? '#181818' : '#ffffff';
}
const inline = (s) => tags(esc(s)).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>');

// Markdown mínimo: tablas, listas (con y sin numerar), negrita, código y llamada para "No consta".
// Escapa antes de generar etiquetas: el texto de los registros nunca se interpreta como HTML.
function md(text) {
    const out = [];
    let rows = null;
    let list = null;
    const close = () => {
        if (rows) { out.push('<table>' + rows.join('') + '</table>'); rows = null; }
        if (list) { out.push('</' + list + '>'); list = null; }
    };
    for (const l of text.split('\n')) {
        const ul = /^\s*[-*] (.*)/.exec(l);
        const ol = /^\s*\d+[.)] (.*)/.exec(l);
        if (/^\s*\|/.test(l)) {
            if (/^[\s|:-]+$/.test(l)) continue;
            if (list) close();
            const cell = rows ? 'td' : 'th';
            rows = rows || [];
            const cells = l.trim().replace(/^\||\|$/g, '').split('|');
            rows.push('<tr>' + cells.map((c) => `<${cell}>${inline(c.trim())}</${cell}>`).join('') + '</tr>');
        } else if (ul || ol) {
            if (rows) close();
            const kind = ul ? 'ul' : 'ol';
            if (list !== kind) { close(); out.push('<' + kind + '>'); list = kind; }
            out.push('<li>' + inline((ul || ol)[1]) + '</li>');
        } else {
            close();
            if (!l.trim()) continue;
            const cls = /^\s*(\*\*)?No consta/i.test(l) ? ' class="c-gap"' : '';
            out.push('<p' + cls + '>' + inline(l) + '</p>');
        }
    }
    close();
    return out.join('');
}

export default class ClaudeChat extends NavigationMixin(LightningElement) {
    // Símbolo de Ayesa Digital como avatar del asistente
    logoFlor = `${AYESA_LOGO}/ayesa-flor.png`;
    items = [];
    draft = '';
    busy = false;
    status = 'Pensando…';
    historial = null;
    html = {};
    raw = {};
    seq = 0;
    scrolledFor = '';
    lastQuestion = '';
    // Perfil activo de Demo Studio (cliente, colores, logo, asistente); null = marca Ayesa de siempre
    marca = null;

    // Preguntas de ejemplo para la pantalla de bienvenida
    suggestions = [
        '¿Cuántas pólizas de Hogar en vigor vencen en los próximos 60 días?',
        '¿Cuántos siniestros abiertos de prioridad alta hay y cuáles son los 5 de mayor importe, con su asegurado?',
        '¿Qué tipologías de campaña hay configuradas y cuántas acciones comerciales abiertas tiene cada una?',
        '¿Qué automatizaciones se ejecutan sobre los siniestros y qué hacen?',
        '¿Qué permisos tiene Carlos Ruiz sobre las pólizas?'
    ];

    connectedCallback() {
        getMarca().then((m) => { this.marca = m; }).catch(() => { /* sin Demo Studio: marca Ayesa */ });
    }

    get avatar() { return this.marca?.logo || this.logoFlor; }
    get avatarCls() { return 'c-avatar__img' + (this.marca?.logo ? ' c-avatar__img_logo' : ''); }
    get titulo() { return this.marca?.nombreAsistente || 'Asistente funcional'; }
    get subtitulo() {
        return this.marca ? `Asistente de ${this.marca.cliente} · Registros · Configuración · Código` : 'Registros · Configuración · Código y automatizaciones';
    }
    get bienvenida() { return this.marca?.bienvenida || '¿En qué te ayudo?'; }
    get chatCls() { return 'c-chat' + (this.marca ? ' c-chat_marca' : ''); }
    get estiloMarca() {
        const p = this.marca?.colorPrimario;
        if (!p) return '';
        const t = textoSobre(p);
        return `--slds-g-color-accent-1:${p};--slds-g-color-on-accent-1:${t};--slds-c-button-brand-color-background:${p};--slds-c-button-brand-color-border:${p};--slds-c-button-brand-text-color:${t}`;
    }

    get isEmpty() { return this.items.length === 0 && !this.busy; }
    get cannotSend() { return this.busy || !this.draft.trim(); }
    get count() { return this.draft.length; }
    get nearLimit() { return this.draft.length > MAX_CHARS - 500; }

    onInput(e) {
        this.draft = e.target.value;
        e.target.style.height = 'auto';
        e.target.style.height = Math.min(e.target.scrollHeight, 136) + 'px';
    }
    onKey(e) {
        if (e.key === 'Enter' && !e.shiftKey) {
            e.preventDefault();
            this.draft = e.target.value;
            this.send();
        }
    }
    onScrollClick(e) {
        const chip = e.target.closest ? e.target.closest('[data-q]') : null;
        if (chip) {
            this.draft = chip.dataset.q;
            this.send();
            return;
        }
        if (e.target.closest && e.target.closest('[data-retry]') && !this.busy && this.lastQuestion) {
            this.draft = this.lastQuestion;
            this.send();
            return;
        }
        const rec = e.target.closest ? e.target.closest('[data-rec]') : null;
        if (rec) {
            e.preventDefault();
            this[NavigationMixin.GenerateUrl]({ type: 'standard__recordPage', attributes: { recordId: rec.dataset.rec, actionName: 'view' } })
                .then((url) => window.open(url, '_blank', 'noopener'));
            return;
        }
        const btn = e.target.closest ? e.target.closest('[data-copy]') : null;
        if (!btn) return;
        const text = this.raw[btn.dataset.copy];
        if (!text || !navigator.clipboard) return;
        navigator.clipboard.writeText(text).then(() => {
            btn.textContent = 'Copiado';
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => { btn.textContent = 'Copiar'; }, 1500);
        }).catch(() => { /* sin permiso de portapapeles: no hacemos nada */ });
    }

    reset() {
        this.items = [];
        this.html = {};
        this.raw = {};
        this.historial = null;
    }

    add(role, text, consultas = []) {
        const id = 'm' + this.seq++;
        const user = role === 'user';
        const n = consultas.length;
        this.html[id] = user ? '<p>' + esc(text).replace(/\n/g, '<br>') + '</p>' : md(text);
        this.raw[id] = text;
        this.items = [...this.items, {
            id,
            isUser: user,
            isAgent: role === 'agent',
            isError: role === 'error',
            rowCls: 'c-row ' + (user ? 'c-row_user' : 'c-row_agent'),
            bubbleCls: 'c-bubble ' + (user ? 'c-bubble_user' : role === 'error' ? 'c-bubble_error' : 'c-bubble_agent'),
            time: new Date().toLocaleTimeString('es-ES', { hour: '2-digit', minute: '2-digit' }),
            consultas: consultas.map((c, i) => ({ id: id + 'q' + i, texto: c })),
            hasQueries: n > 0,
            queriesLabel: `${n} consulta${n === 1 ? '' : 's'} al entorno`
        }];
    }

    async send() {
        const text = this.draft.trim();
        if (this.busy || !text) return;
        this.draft = '';
        const ta = this.template.querySelector('.c-input');
        if (ta) { ta.value = ''; ta.style.height = 'auto'; }
        this.busy = true;
        this.status = 'Pensando…';
        this.add('user', text);
        this.lastQuestion = text;
        // Si el turno no termina bien se descarta entero, para que reintentar parta de un historial válido
        const inicio = this.historial;
        const consultas = [];
        try {
            let pregunta = text;
            for (let paso = 0; paso < MAX_PASOS; paso++) {
                // eslint-disable-next-line no-await-in-loop
                const r = await conversar({ historial: this.historial, pregunta });
                this.historial = r.historial;
                consultas.push(...(r.consultas || []));
                if (!r.continuar) {
                    if (r.texto) {
                        this.add('agent', r.texto, consultas);
                    } else {
                        this.historial = inicio;
                        this.add('error', 'El asistente no ha devuelto respuesta. Inténtalo de nuevo.');
                    }
                    return;
                }
                pregunta = null;
                this.status = `Consultando el entorno (${consultas.length})…`;
            }
            this.historial = inicio;
            this.add('error', 'He necesitado demasiados pasos. Prueba a hacer la pregunta más concreta.');
        } catch (e) {
            this.historial = inicio;
            this.add('error', e?.body?.message || e?.message || 'Error inesperado.');
        } finally {
            this.busy = false;
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            setTimeout(() => { const t = this.template.querySelector('.c-input'); if (t) t.focus(); }, 0);
        }
    }

    renderedCallback() {
        for (const el of this.template.querySelectorAll('.c-bubble[data-id]')) {
            const h = this.html[el.dataset.id];
            if (h !== undefined && !el.dataset.done) { el.innerHTML = h; el.dataset.done = '1'; }
        }
        // Solo baja al final cuando hay mensajes nuevos o cambia el estado, para no pelear con el scroll del usuario.
        const sig = this.items.length + ':' + this.busy;
        if (sig !== this.scrolledFor) {
            this.scrolledFor = sig;
            const s = this.template.querySelector('.c-scroll');
            if (s) s.scrollTop = this.isEmpty ? 0 : s.scrollHeight;
        }
    }
}
