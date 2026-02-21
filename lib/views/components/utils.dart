import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Widget buildInfoRow(
  String label,
  String value, {
  double? size,
  Widget? otherComponent,
}) {
  return Row(
    children: [
      Text(
        label,
        style: TextStyle(
          color: Color(0xff0c4454),
          fontSize: size ?? 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(width: 10),
      otherComponent ??
          Expanded(child: Text(value, style: TextStyle(fontSize: size ?? 14))),
    ],
  );
}

Widget buildInputField(
  BuildContext context,
  String text, {
  TextEditingController? controller,
  int? maxLength,
  GestureTapCallback? onTap,
  FormFieldSetter<String>? onSaved,
  bool validator = true,
  TextInputType? keyboardType,
  TextCapitalization? caps,
  bool multiline = false,
  bool enabled = true,
}) {
  return TextFormField(
    decoration: InputDecoration(
      hintText: text,
      hintStyle: Theme.of(context).textTheme.bodyMedium,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide.none,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    ),
    controller: controller,
    style: Theme.of(context).textTheme.bodyMedium,
    textCapitalization: caps ?? TextCapitalization.none,
    maxLength: maxLength,
    maxLines: multiline ? null : 1,
    keyboardType:
        keyboardType ??
        (multiline ? TextInputType.multiline : TextInputType.none),
    onTap: onTap,
    readOnly: !enabled,
    validator:
        validator
            ? (value) {
              if (value == null || value.isEmpty) {
                return 'Por favor completa este campo';
              }
              return null;
            }
            : null,
    onSaved: onSaved,
  );
}

void showInfoDialog(
  BuildContext context,
  String title,
  String msg, {
  String? linkText,
  Function()? onClickLink,
}) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: msg,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (linkText != null)
                TextSpan(
                  text: linkText,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    decoration: TextDecoration.underline,
                    fontFamily: 'Poppins',
                    fontSize: 13,
                  ),
                  recognizer: TapGestureRecognizer()..onTap = onClickLink,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Aceptar'),
          ),
        ],
      );
    },
  );
}

showMessenger(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
