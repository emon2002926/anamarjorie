import 'strings_base.dart';

class ChildrenStrings {
  ChildrenStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'children_title': 'Children',
      'children_subtitle': 'Every child has a diary of their own.',
      'children_empty': 'No children yet.',
      'children_add': 'Add child',
      'children_no_birthday': 'Add a birthday',
      'child_new': 'Add child',
      'child_edit': 'Child info',
      'child_photo_add': 'Add photo',
      'child_photo_change': 'Change photo',
      'child_photo_view': 'View {name}’s photo',
      'child_name': 'Name',
      'child_name_hint': 'Your child’s name',
      'child_name_missing': 'Please enter your child’s name.',
      'child_birthday': 'Birthday',
      'child_birthday_hint': 'Choose a date',
      'child_birthday_clear': 'Remove birthday',
      'child_age': 'Age: {age}',
      'child_saved': 'Saved.',
      'child_limit_one': 'Your {plan} plan includes 1 child.',
      'child_limit_many': 'Your {plan} plan includes {n} children.',
      'child_remove': 'Remove child',
      'child_remove_title': 'Remove {name}?',
      'child_remove_none':
          'The name, photo and birthday are deleted. This can’t be undone.',
      'child_remove_one':
          'Their diary is deleted too: 1 memory with its photos, videos and recordings. This can’t be undone.',
      'child_remove_many':
          'Their diary is deleted too: {n} memories with all photos, videos and recordings. This can’t be undone.',
      'child_remove_confirm': 'Remove',
      'child_removed': '{name} was removed.',
      'age_newborn': 'under 1 month',
      'age_month': '1 month',
      'age_months': '{n} months',
      'age_years': '{n} years',
    },
    'es': {
      'children_title': 'Hijos',
      'children_subtitle': 'Cada hijo tiene su propio diario.',
      'children_empty': 'Aún no has añadido hijos.',
      'children_add': 'Añadir hijo',
      'children_no_birthday': 'Añade su fecha de nacimiento',
      'child_new': 'Añadir hijo',
      'child_edit': 'Sus datos',
      'child_photo_add': 'Añadir foto',
      'child_photo_change': 'Cambiar foto',
      'child_photo_view': 'Ver la foto de {name}',
      'child_name': 'Nombre',
      'child_name_hint': 'Nombre de tu hijo o hija',
      'child_name_missing': 'Por favor, escribe el nombre.',
      'child_birthday': 'Fecha de nacimiento',
      'child_birthday_hint': 'Elige una fecha',
      'child_birthday_clear': 'Quitar la fecha',
      'child_age': 'Edad: {age}',
      'child_saved': 'Guardado.',
      'child_limit_one': 'Tu plan {plan} incluye 1 hijo.',
      'child_limit_many': 'Tu plan {plan} incluye {n} hijos.',
      'child_remove': 'Eliminar del diario',
      'child_remove_title': '¿Eliminar a {name}?',
      'child_remove_none':
          'Se borran el nombre, la foto y la fecha de nacimiento. Esto no se puede deshacer.',
      'child_remove_one':
          'También se borra su diario: 1 recuerdo con sus fotos, videos y grabaciones. Esto no se puede deshacer.',
      'child_remove_many':
          'También se borra su diario: {n} recuerdos con todas sus fotos, videos y grabaciones. Esto no se puede deshacer.',
      'child_remove_confirm': 'Eliminar',
      'child_removed': 'Eliminamos a {name}.',
      'age_newborn': 'menos de 1 mes',
      'age_month': '1 mes',
      'age_months': '{n} meses',
      'age_years': '{n} años',
    },
  };
}
