/**
 * Asistente funcional (LWC claudeChat): chat con Claude que consulta el entorno en solo lectura y con los permisos del usuario.
 * Cada llamada hace UNA petición a la API (un callout, máx. 120 s); el bucle de herramientas lo lleva el LWC.
 * La clave de la API vive en la Named Credential "Anthropic", nunca en el código.
 */
public with sharing class ClaudeChatController {
    private static final String ENDPOINT = 'callout:Anthropic/v1/messages';
    private static final String MODELO = 'claude-opus-5-5';
    private static final Integer MAX_TOKENS = 16000;
    private static final Integer MAX_TEXTO = 4000;

    /** Resultado de un paso de la conversación. */
    public class Respuesta {
        @AuraEnabled public String historial;
        @AuraEnabled public Boolean continuar;
        @AuraEnabled public String texto;
        @AuraEnabled public List<String> consultas;
    }

    /**
     * Ejecuta un paso de la conversación.
     * @param historial mensajes anteriores en JSON (opaco para el LWC); null al empezar
     * @param pregunta nueva pregunta del usuario; null cuando solo se devuelven resultados de herramientas
     * @return texto de la respuesta, consultas ejecutadas y si hace falta otro paso
     */
    @AuraEnabled
    public static Respuesta conversar(String historial, String pregunta) {
        if (pregunta != null && pregunta.trim().length() > MAX_TEXTO) {
            throw fallo('El mensaje debe tener como máximo ' + MAX_TEXTO + ' caracteres.');
        }
        List<Object> mensajes = String.isBlank(historial) ? new List<Object>() : (List<Object>) JSON.deserializeUntyped(historial);
        if (String.isNotBlank(pregunta)) {
            mensajes.add(new Map<String, Object>{ 'role' => 'user', 'content' => pregunta.trim() });
        }

        Map<String, Object> respuestaApi = llamarClaude(mensajes);
        List<Object> contenido = (List<Object>) respuestaApi.get('content');
        // El contenido se devuelve tal cual (incluidos los bloques de razonamiento): la API exige recibirlo sin cambios
        mensajes.add(new Map<String, Object>{ 'role' => 'assistant', 'content' => contenido });

        Respuesta respuesta = new Respuesta();
        respuesta.consultas = new List<String>();
        respuesta.texto = extraerTexto(contenido);
        String motivo = (String) respuestaApi.get('stop_reason');
        respuesta.continuar = motivo == 'tool_use';

        if (respuesta.continuar) {
            List<Object> resultados = new List<Object>();
            for (Object bloque : contenido) {
                Map<String, Object> b = (Map<String, Object>) bloque;
                if (b.get('type') == 'tool_use') {
                    resultados.add(ClaudeChatHerramientas.ejecutar(b, respuesta.consultas));
                }
            }
            // Todos los resultados en un único mensaje de usuario
            mensajes.add(new Map<String, Object>{ 'role' => 'user', 'content' => resultados });
        } else if (motivo == 'refusal') {
            respuesta.texto = 'No puedo ayudar con esa petición.';
        } else if (motivo == 'max_tokens') {
            respuesta.texto += '\n[Respuesta incompleta: demasiado larga]';
        }
        respuesta.historial = JSON.serialize(mensajes);
        return respuesta;
    }

    /**
     * Marca del cliente de la demo (perfil activo de Demo Studio): cliente, colores, logo, nombre del asistente y bienvenida.
     * null si no hay perfil activo o Demo Studio no está en la org: el chat se ve como siempre.
     */
    @AuraEnabled
    public static Map<String, Object> marca() {
        return (Map<String, Object>) demoStudio('marca');
    }

    // Enlace débil con Demo Studio (otro proyecto, no está en todas las orgs, p. ej. demo-dev): sin dependencia de compilación
    private static Object demoStudio(String accion) {
        Type perfilDemo = Type.forName('PerfilDemo');
        return perfilDemo == null ? null : ((Callable) perfilDemo.newInstance()).call(accion, null);
    }

    private static String instrucciones() {
        String contexto = (String) demoStudio('contexto');
        return contexto == null ? ClaudeChatHerramientas.INSTRUCCIONES : ClaudeChatHerramientas.INSTRUCCIONES + '\n\n' + contexto;
    }

    private static Map<String, Object> llamarClaude(List<Object> mensajes) {
        Map<String, Object> cuerpo = new Map<String, Object>{
            'model' => MODELO,
            'max_tokens' => MAX_TOKENS,
            'output_config' => new Map<String, Object>{ 'effort' => 'medium' },
            'system' => instrucciones(),
            'tools' => ClaudeChatHerramientas.definiciones(),
            'messages' => mensajes,
            'cache_control' => new Map<String, Object>{ 'type' => 'ephemeral' },
            // Si el modelo rechaza la petición, la API la reintenta en un modelo alternativo
            'fallbacks' => 'default'
        };
        HttpRequest peticion = new HttpRequest();
        peticion.setEndpoint(ENDPOINT);
        peticion.setMethod('POST');
        peticion.setTimeout(120000);
        peticion.setHeader('content-type', 'application/json');
        peticion.setHeader('anthropic-version', '2026-10-21');
        peticion.setHeader('anthropic-beta', 'server-side-fallback-2026-07-01');
        peticion.setBody(JSON.serialize(cuerpo));

        HttpResponse resultado = new Http().send(peticion);
        if (resultado.getStatusCode() != 200) {
            throw fallo('Error de la API de Claude (' + resultado.getStatusCode() + '): ' + resultado.getBody().left(300));
        }
        return (Map<String, Object>) JSON.deserializeUntyped(resultado.getBody());
    }

    private static String extraerTexto(List<Object> contenido) {
        List<String> partes = new List<String>();
        for (Object bloque : contenido) {
            Map<String, Object> b = (Map<String, Object>) bloque;
            if (b.get('type') == 'text') {
                partes.add((String) b.get('text'));
            }
        }
        return String.join(partes, '\n').trim();
    }

    private static AuraHandledException fallo(String mensaje) {
        AuraHandledException error = new AuraHandledException(mensaje);
        error.setMessage(mensaje);
        return error;
    }
}
