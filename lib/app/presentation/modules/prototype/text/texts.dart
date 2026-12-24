/// Textos del prototipo.
library;

const urlLabel = 'URL del vídeo';
const pasteTooltip = 'Pegar';
const listenLabel = 'Escuchar';
const downloadOnlyLabel = 'Descargar';
const invalidUrlMsg = 'Pega una URL que empiece por http';
const qualityHigh = 'Alta';
const qualityMedium = 'Media';
const qualityLow = 'Baja';
const downloadsTitle = 'Descargas';
const episodesTitle = 'Descargados';
const noEpisodesMsg = 'Todavía no hay audios';
const queuedMsg = 'En espera';
const preparingMsg = 'Preparando (resolviendo YouTube)…';
const updateLabel = 'Actualizar';
const restartLabel = 'Reiniciar';
const loadingEngineMsg = 'Arrancando Python…';
const upToDateMsg = 'yt-dlp ya está al día';

String updatedMsg(String version) =>
    'yt-dlp $version descargado. Reinicia para usarlo.';
