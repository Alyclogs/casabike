import 'package:taller/controllers/email_sender.dart';
import 'package:taller/controllers/sms_sender.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/views/change_password_screen2.dart';
import 'package:taller/views/components/loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:taller/views/forgot_password_screen.dart';
import 'package:taller/views/verify_number_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'components/utils.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<StatefulWidget> createState() => VerifyEmailScreenState();
}

class VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _emailController = TextEditingController();

  void _nextStep() async {
    loadingScreen(context);
    final matchedUser = await UsuarioProvider.instance.getRegistroPorEmail(
      _emailController.text,
    );
    Navigator.pop(context);

    if (matchedUser != null) {
      return showInfoDialog(
        context,
        "Error",
        "Ya existe una cuenta con el correo electrónico ingresado. Si no recuerdas tu contraseña, reestablécela ",
        linkText: 'aquí',
        onClickLink:
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => ForgotPasswordScreen()),
            ),
      );
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (context) => EmailSenderScreen(
              email: _emailController.text,
              subject: EmailSubject.verifyEmail,
              onVerified: () {
                UsuarioProvider.instance.usuarioActual.correo =
                    _emailController.text;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => VerifyNumberScreen()),
                );
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Vincula tu correo electrónico a tu cuenta",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              SizedBox(height: 52),
              Text(
                'Ingresa tu correo electrónico',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 52),
              TextField(
                controller: _emailController,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLength: 9,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Correo electrónico',
                  hintStyle: Theme.of(context).textTheme.bodyMedium,
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
              SizedBox(height: 52),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () {
                        _nextStep();
                      },
                      child: Text(
                        'Siguiente',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
