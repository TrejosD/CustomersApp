import 'package:easy_localization/easy_localization.dart';
import 'package:formz/formz.dart';

// Define input validation errors
enum NameError { empty, format }

// Extend FormzInput and provide the input type and error type.
class Name extends FormzInput<String, NameError> {
  static final RegExp nameRegExp = RegExp(
    r"^[A-Za-zÁÉÍÓÚÜáéíóúüñÑ]+(?:[ '\-][A-Za-zÁÉÍÓÚÜáéíóúüñÑ]+)*$",
  );

  // Call super.pure to represent an unmodified form input.
  const Name.pure() : super.pure('');

  // Call super.dirty to represent a modified form input.
  const Name.dirty(super.value) : super.dirty();

  String? get errorMessage {
    if (isValid || isPure) return null;

    if (displayError == NameError.empty) return 'requiredSpaceError'.tr();
    if (displayError == NameError.format) {
      return 'formatNameError'.tr();
    }

    return null;
  }

  // Override validator to handle validating a given input value.
  @override
  NameError? validator(String value) {
    if (value.isEmpty || value.trim().isEmpty) return NameError.empty;
    if (!nameRegExp.hasMatch(value)) return NameError.format;

    return null;
  }
}
