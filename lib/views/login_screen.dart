import 'package:taller/views/components/bottom_navbar.dart';
import 'package:taller/views/components/loading_screen.dart';
import 'package:taller/views/forgot_password_screen.dart';
import 'package:taller/views/register_screen.dart';
import 'package:taller/views/splash_screen.dart';
import 'package:flutter/material.dart';
import '../controllers/net_controller.dart';
import '../models/providers/usuario_provider.dart';
import '../models/usuario.dart';
import 'components/utils.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<StatefulWidget> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _correoController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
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

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState?.save();

      String correo = _correoController.text.trim();
      String pass = _passController.text.trim();
      bool existe = false;

      loadingScreen(context);
      existe = await bd.validarUsuario(correo, Usuario.encryptPassword(pass));
      if (existe) {
        Usuario? usuario;
        usuario = await bd.getUsuario(correo, Usuario.encryptPassword(pass));

        if (usuario != null) {
          setState(() {
            bd.usuarioActual = usuario!;
          });
          await UsuarioProvider.instance.guardarSesion(usuario.id.oid);
          if (mounted) {
            Navigator.pop(context);

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => BottomNavBar()),
            );
            return;
          }
        }
      }
      if (mounted) {
        Navigator.pop(context);
        showInfoDialog(context, "Error", "Correo o contraseña incorrectos");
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
                  Container(
                    width: 350,
                    height: 270,
                    decoration: ShapeDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(45),
                          bottomRight: Radius.circular(45),
                        ),
                      ),
                      image: DecorationImage(
                        image: AssetImage('assets/casabike_logo.png'),
                        fit: BoxFit.cover
                      ),
                    ),
                  ),
                  SizedBox(height: 28),
                  Text(
                    'Bienvenido de nuevo',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Ingrese los credenciales vinculados a su cuenta',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 36),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _correoController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Correo electrónico',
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
                          style: Theme.of(context).textTheme.bodyMedium,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingrese su correo electrónico';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 5),
                        TextFormField(
                          controller: _passController,
                          decoration: InputDecoration(
                            hintText: 'Contraseña',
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
                            suffixIcon: IconButton(
                              icon: Icon(
                                _passVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Theme.of(context).primaryColorDark,
                              ),
                              onPressed: () {
                                setState(() {
                                  _passVisible = !_passVisible;
                                });
                              },
                            ),
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                          obscureText: !_passVisible,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingrese su contraseña';
                            }
                            return null;
                          },
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: Theme.of(context).primaryColorDark,
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                              decorationColor:
                                  Theme.of(context).primaryColorDark,
                            ),
                          ),
                        ),
                        SizedBox(height: 15),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Theme.of(context).primaryColor,
                          ),
                          onPressed: () {
                            _login();
                          },
                          child: Text(
                            'Ingresar',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                        SizedBox(height: 10),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: Theme.of(context).primaryColor,
                              width: 3,
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Registrarme',
                            style: TextStyle(color: Colors.black),
                          ),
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
}
