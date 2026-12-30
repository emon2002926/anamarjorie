import 'strings_base.dart';

class GalleryStrings {
  GalleryStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'title': 'Gallery',
      'subtitle': 'All your precious moments in one place',
      'kind_all': 'All Media',
      'kind_photo': 'Photos',
      'kind_video': 'Videos',
      'kind_audio': 'Audio',
      'all_children': 'All Children',
      'items_one': '1 item',
      'items_many': '{n} items',
      'month_open': 'Show {month}',
      'month_close': 'Hide {month}',
      'search': 'Search',
      'search_hint': 'Search in your notes',
      'search_close': 'Close search',
      'filter': 'Filter',
      'filter_favorites': 'Only favorites',
      'filter_month': 'Go to a month',
      'empty':
          'Nothing here yet. The photos, videos and recordings of your memories show up here.',
      'nothing_found': 'Nothing found.',
      'show_all': 'Show everything',
      'load_failed': 'Could not load your gallery.',
      'item_photo': 'Photo, {date}',
      'item_video': 'Video, {date}',
      'item_audio': 'Voice recording, {date}',
      'open_memory': 'Open memory',
    },
    'es': {
      'title': 'Galería',
      'subtitle': 'Todos tus momentos en un solo lugar',
      'kind_all': 'Todo',
      'kind_photo': 'Fotos',
      'kind_video': 'Videos',
      'kind_audio': 'Audio',
      'all_children': 'Todos',
      'items_one': '1 elemento',
      'items_many': '{n} elementos',
      'month_open': 'Mostrar {month}',
      'month_close': 'Ocultar {month}',
      'search': 'Buscar',
      'search_hint': 'Busca en tus notas',
      'search_close': 'Cerrar la búsqueda',
      'filter': 'Filtrar',
      'filter_favorites': 'Solo favoritos',
      'filter_month': 'Ir a un mes',
      'empty':
          'Aún no hay nada. Aquí verás las fotos, los videos y las grabaciones de tus recuerdos.',
      'nothing_found': 'No encontramos nada.',
      'show_all': 'Mostrar todo',
      'load_failed': 'No pudimos cargar tu galería.',
      'item_photo': 'Foto, {date}',
      'item_video': 'Video, {date}',
      'item_audio': 'Grabación de voz, {date}',
      'open_memory': 'Abrir recuerdo',
    },
  };
}
