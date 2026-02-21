import 'package:taller/controllers/sms_sender.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/views/change_password_screen2.dart';
import 'package:taller/views/components/loading_screen.dart';
import 'package:flutter/material.dart';
import 'package:taller/views/onboarding_screen.dart';
import 'package:taller/views/verify_email_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'components/utils.dart';

class VerifyNumberScreen extends StatefulWidget {
  const VerifyNumberScreen({super.key});

  @override
  State<StatefulWidget> createState() => VerifyNumberScreenState();
}

class VerifyNumberScreenState extends State<VerifyNumberScreen> {
  final _telfController = TextEditingController();

  void _nextStep() async {
    loadingScreen(context);
    final matchedUser = await UsuarioProvider.instance.getRegistro(
      _telfController.text,
    );

    if (matchedUser != null) {
      Navigator.pop(context);
      return showInfoDialog(
        context,
        "Error",
        "Ya existe una cuenta con el número de teléfono ingresado.",
      );
    }
    final validNumber = await validateNumber(_telfController.text);
    Navigator.pop(context);

    if (validNumber) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => SmsSenderScreen(
                telephoneNumber: _telfController.text,
                onVerified: () async {
                  Navigator.pop(context);
                  UsuarioProvider.instance.usuarioActual.telefono = _telfController.text;
                  await UsuarioProvider.instance.addRegistro(UsuarioProvider.instance.usuarioActual);
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => OnboardingScreen(action: 'register',)),
                  );
                },
              ),
        ),
      );
    } else {
      showInfoDialog(context, 'Error', 'El número ingresado no es válido');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                "Vincula tu número de teléfono a tu cuenta",
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 52),
              Text(
                'Ingresa tu número de teléfono',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: 52),
              TextField(
                controller: _telfController,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLength: 9,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Número de teléfono',
                  hintStyle: Theme.of(context).textTheme.bodyMedium,
                  filled: true,
                  fillColor: Colors.white,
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
    );
  }
}
