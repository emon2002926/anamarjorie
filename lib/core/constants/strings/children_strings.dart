import 'strings_base.dart';

class ChildrenStrings {
  ChildrenStrings._();

  static String get(String key, [Map<String, String>? args]) =>
      StringsBase.pick(_strings, key, args);

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'children_title': 'Children',
      'children_subtitle': 'The children this diary is about.',
      'children_empty': 'No children yet.',
      'children_add': 'Add child',
      'children_no_birthday': 'Add a birthday',
      'child_new': 'Add child',
      'child_edit': 'Child info',
      'child_photo_add': 'Add photo',
      'child_photo_change': 'Change photo',
      'child_name': 'Name',
      'child_name_hint': 'Your child’s name',
      'child_name_missing': 'Please enter your child’s name.',
      'child_birthday': 'Birthday',
      'child_birthday_hint': 'Choose a date',
      'child_birthday_clear': 'Remove birthday',
      'child_age': 'Age: {age}',
      'child_saved': 'Saved.',
      'child_remove': 'Remove child',
      'child_remove_title': 'Remove {name}?',
      'child_remove_body':
          'The name, photo and birthday are deleted. Your memories stay.',
      'child_remove_confirm': 'Remove',
      'child_removed': '{name} was removed.',
      'age_newborn': 'under 1 month',
      'age_month': '1 month',
      'age_months': '{n} months',
      'age_years': '{n} years',
    },
    'es': {
      'children_title': 'Hijos',
      'children_subtitle': 'Los niños de este diario.',
      'children_empty': 'Aún no has añadido hijos.',
      'children_add': 'Añadir hijo',
      'children_no_birthday': 'Añade su fecha de nacimiento',
      'child_new': 'Añadir hijo',
      'child_edit': 'Sus datos',
      'child_photo_add': 'Añadir foto',
      'child_photo_change': 'Cambiar foto',
      'child_name': 'Nombre',
      'child_name_hint': 'Nombre de tu hijo o hija',
      'child_name_missing': 'Por favor, escribe el nombre.',
      'child_birthday': 'Fecha de nacimiento',
      'child_birthday_hint': 'Elige una fecha',
      'child_birthday_clear': 'Quitar la fecha',
      'child_age': 'Edad: {age}',
      'child_saved': 'Guardado.',
      'child_remove': 'Eliminar del diario',
      'child_remove_title': '¿Eliminar a {name}?',
      'child_remove_body':
          'Se borran el nombre, la foto y la fecha de nacimiento. Tus recuerdos se quedan.',
      'child_remove_confirm': 'Eliminar',
      'child_removed': 'Eliminamos a {name}.',
      'age_newborn': 'menos de 1 mes',
      'age_month': '1 mes',
      'age_months': '{n} meses',
      'age_years': '{n} años',
    },
  };
}
