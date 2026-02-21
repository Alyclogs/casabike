import 'dart:convert';
import 'dart:math';
import 'package:taller/views/components/utils.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

enum EmailSubject { verifyEmail, resetPassword, citaDetails }

Future<String?> sendEmail(String email,
  EmailSubject subject,
  Map<String, String>? props,
) async {

  final random = Random();
  String? code;
  if (subject != EmailSubject.citaDetails) {
    code = '${random.nextInt(90000) + 10000}';
  }

  final asunto =
      subject == EmailSubject.verifyEmail
          ? 'verify-email'
          : subject == EmailSubject.resetPassword
          ? 'reset-password'
          : 'cita-details';
  try {
    final body =
        subject == EmailSubject.verifyEmail
            ? json.encode({ 'correo': email, 'codigo': code})
            : subject == EmailSubject.resetPassword && props != null
            ? json.encode({...props, 'correo': email, 'codigo': code})
            : props != null ? json.encode({ ...props, 'correo': email})
    : json.encode(props);

    final response = await http.post(
      Uri.parse('${dotenv.env["EMAIL_API_URL"] as String}/$asunto'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      print(
        'Email enviado con asunto: $asunto. ${subject != EmailSubject.citaDetails ? 'Código: $code' : ''}',
      );
      return subject != EmailSubject.citaDetails ? code : props?["cita_code"];
    } else {
      print("Email no enviado: ${jsonDecode(response.body)}");
    }
    return null;
  } catch (e) {
    print("No se ha podido enviar el mensaje al correo ingresado $e");
    return null;
  }
}

class EmailSenderScreen extends StatefulWidget {
  final String email;
  final EmailSubject subject;
  final Map<String, String>? props;

  final Function() onVerified;

  const EmailSenderScreen({
    super.key,
    required this.email,
    required this.subject,
    this.props,
    required this.onVerified,
  });

  @override
  State<EmailSenderScreen> createState() => _EmailSenderScreenState();
}

class _EmailSenderScreenState extends State<EmailSenderScreen> {
  final codeEditingController = TextEditingController();
  String? codeSent;
  int secondsToResend = 31;

  @override
  void initState() {
    super.initState();
    _initEmailService();
  }

  @override
  void dispose() {
    codeEditingController.dispose();
    super.dispose();
  }

  void _initEmailService() {
    _sendCode();
    codeEditingController.addListener(() => _codeValidator());
  }

  void _sendCode() async {
    try {
      codeSent = await sendEmail(widget.email, widget.subject, widget.props);
      if (codeSent != null) {
        setState(() {
          secondsToResend = 31;
        });
        _resetCounter();
      }
    } catch (e) {
      showInfoDialog(
        context,
        'Error',
        'Ocurrió un error al enviar el correo. Inténtelo de nuevo más tarde',
      );
    }
  }

  void _codeValidator() {
    if (codeEditingController.text == codeSent) {
      Future.delayed(Duration(seconds: 1), () {
        widget.onVerified();
      });
    }
  }

  void _resetCounter() {
    if (secondsToResend > 0) {
      Future.delayed(Duration(seconds: 1), () {
        setState(() {
          secondsToResend--;
        });
        _resetCounter();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 20,
        color: Color.fromRGBO(30, 60, 87, 1),
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color.fromRGBO(234, 239, 243, 1)),
        borderRadius: BorderRadius.circular(20),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Theme.of(context).primaryColor),
      borderRadius: BorderRadius.circular(8),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: const Color.fromRGBO(234, 239, 243, 1),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        //automaticallyImplyLeading: false,
        title: Padding(
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 36),
          child: Text('Validación de correo electrónico'),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ingrese el código enviado al correo',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            widget.email,
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 64),
          Pinput(
            controller: codeEditingController,
            length: 5,
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: focusedPinTheme,
            submittedPinTheme: submittedPinTheme,
            pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
            validator: (value) {
              if (value != null && value != codeSent) {
                return 'Código incorrecto';
              }
              return null;
            },
            showCursor: true,
          ),
          const SizedBox(height: 42),
          Text(
            'No recibiste el código?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          TextButton(
            onPressed: secondsToResend == 0 ? _sendCode : null,
            child: Text(
              'Reenviar',
              style: TextStyle(
                decoration: TextDecoration.underline,
                fontFamily: 'Poppins',
                color:
                    secondsToResend == 0
                        ? Theme.of(context).primaryColor
                        : Colors.grey,
                fontSize: 13,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          if (secondsToResend > 0 && secondsToResend < 31) ...[
            Text(
              'Puedes solicitar un nuevo código en $secondsToResend segundos',
              style: TextStyle(color: Colors.grey, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
