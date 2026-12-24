/// Textos de Configuración.
library;

const updateLabel = 'Actualizar';
const restartLabel = 'Reiniciar';
const loadingEngineMsg = 'Arrancando Python…';
const upToDateMsg = 'yt-dlp ya está al día';

String updatedMsg(String version) =>
    'yt-dlp $version descargado. Reinicia para usarlo.';
const instanceTitle = 'Instancia';
const changeLabel = 'Cambiar';
const testLabel = 'Probar';
const qualityTitle = 'Calidad de audio';
const qualityHigh = 'Alta';
const qualityMedium = 'Media';
const qualityLow = 'Baja';
const variantTitle = 'Volumen';
const variantOriginal = 'Original';
const variantLeveled = 'Nivelado';
const variantHelp =
    'Nivelado sube las partes bajas y baja las altas. No todos los vídeos lo '
    'ofrecen.';
const engineTitle = 'Motor de descarga';

String connectedMsg(String version) => 'Conectado: Invidious $version';

const sessionTitle = 'Sesión';
const loginLabel = 'Iniciar sesión';
const logoutLabel = 'Cerrar sesión';
const loginHelp =
    'Se abre tu instancia en el navegador. La app solo recibe un token para '
    'leer tus suscripciones y listas.';

String loggedInMsg(String username) => 'Sesión iniciada como $username';
