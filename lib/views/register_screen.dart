import 'package:mongo_dart/mongo_dart.dart' as mongo;
import 'package:taller/controllers/email_sender.dart';
import 'package:taller/views/forgot_password_screen.dart';
import 'package:taller/views/components/loading_screen.dart';
import 'package:taller/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:taller/views/verify_number_screen.dart';
import '../controllers/net_controller.dart';
import '../models/providers/usuario_provider.dart';
import '../models/usuario.dart';
import './components/utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<StatefulWidget> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passController = TextEditingController();
  final TextEditingController _pass2Controller = TextEditingController();
  final TextEditingController _nombresController = TextEditingController();
  final TextEditingController _apellidosController = TextEditingController();
  final TextEditingController _correoController = TextEditingController();
  final bd = UsuarioProvider.instance;
  late bool _passVisible = false;
  final netController = NetworkController();

  @override
  void initState() {
    super.initState();
    netController.checkInternetConnection(
      onInternetConnected: _onInternetConnected,
      onInternetDisconnected: _onInternetDisconnected,
    );
  }

  @override
  void dispose() {
    super.dispose();
    netController.listener.cancel();
  }

  void _onInternetConnected() {
    setState(() {});
  }

  void _onInternetDisconnected() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SplashScreen(action: 'checkInternet'),
      ),
    );
  }

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState?.save();

      String pass = _passController.text.trim();
      String pass2 = _pass2Controller.text.trim();
      String nombres = _nombresController.text.trim();
      String apellidos = _apellidosController.text.trim();
      String correo = _correoController.text.trim();
      Usuario? existe;

      if (pass != pass2) {
        showInfoDialog(context, "Error", "Las contraseñas no coinciden");
        return;
      } else {
        loadingScreen(context);
        existe = await bd.getRegistroPorEmail(correo);

        if (existe == null) {
          if (mounted) Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => EmailSenderScreen(email: correo, subject: EmailSubject.verifyEmail, onVerified: () {
                    Usuario usuario = Usuario(id: mongo.ObjectId(), nombres: nombres, apellidos: apellidos,
                        rol: 'Usuario', correo: correo, contrasena: Usuario.encryptPassword(pass));
                    UsuarioProvider.instance.usuarioActual = usuario;
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => VerifyNumberScreen()));
                  })
            ),
          );
        } else {
          if (mounted) {
            Navigator.pop(context);
            showInfoDialog(
              context,
              "Error",
              "Ya existe una cuenta con el correo electrónico ingresado. Si no recuerdas la contraseña, reestablécela ",
              linkText: 'aquí',
              onClickLink:
                  () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordScreen(),
                    ),
                  ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(left: 16, right: 16, top: 24),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Text(
                    'Registro',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: 30),
                  Text(
                    'Crea tu cuenta para comenzar',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 52),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildInputField(
                          context,
                          _nombresController,
                          "Nombres",
                          caps: TextCapitalization.sentences,
                          inputType: TextInputType.text,
                        ),
                        SizedBox(height: 10),
                        _buildInputField(
                          context,
                          _apellidosController,
                          "Apellidos",
                          caps: TextCapitalization.sentences,
                          inputType: TextInputType.text,
                        ),
                        SizedBox(height: 10),
                        _buildInputField(
                          context,
                          _correoController,
                          "Correo electrónico",
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Ingresa un correo";
                            } else if (!RegExp(
                              r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
                            ).hasMatch(value)) {
                              return "Correo inválido";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        _buildInputField(
                          context,
                          _passController,
                          "Crea una contraseña",
                          password: true,
                        ),
                        SizedBox(height: 10),
                        _buildInputField(
                          context,
                          _pass2Controller,
                          "Repite tu contraseña",
                          password: true,
                        ),
                        SizedBox(height: 52),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor:
                                      Theme.of(context).primaryColor,
                                ),
                                onPressed: () async {
                                  await _register();
                                },
                                child: Text(
                                  'Registrarme',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  side: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                    width: 3,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                child: Text(
                                  'Iniciar sesión',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(
    BuildContext context,
    TextEditingController controller,
    String text, {
    int? maxLength,
    bool password = false,
    TextInputType? inputType,
    Function()? onTap,
    Function(String value)? onSaved,
    bool enabled = true,
    TextCapitalization? caps,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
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
        suffixIcon:
            password
                ? IconButton(
                  icon: Icon(
                    _passVisible ? Icons.visibility : Icons.visibility_off,
                    color: Theme.of(context).primaryColorDark,
                  ),
                  onPressed: () {
                    setState(() {
                      _passVisible = !_passVisible;
                    });
                  },
                )
                : null,
      ),
      maxLength: maxLength,
      keyboardType: inputType ?? TextInputType.text,
      textCapitalization: caps ?? TextCapitalization.none,
      style: Theme.of(context).textTheme.bodyMedium,
      obscureText: password ? !_passVisible : false,
      onTap: onTap,
      readOnly: !enabled,
      validator:
          validator ??
          (value) {
            if (value == null || value.isEmpty) {
              return 'Por favor, rellena este campo';
            }
            if (value.isEmpty ||
                (password &&
                    (value.length < 6 ||
                        !RegExp(".*[0-9].*").hasMatch(value ?? '')))) {
              return 'La contraseña debe tener al menos 6 carácteres y números';
            }
            return null;
          },
    );
  }
}
