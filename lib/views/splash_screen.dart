import 'package:taller/controllers/auth_controller.dart';
import 'package:taller/controllers/net_controller.dart';
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/views/components/bottom_navbar.dart';
import 'package:flutter/material.dart';
import '../models/providers/cita_provider.dart';
import '../models/providers/notificacion_provider.dart';
import '../models/usuario.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  final String action;
  const SplashScreen({super.key, required this.action});

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final netController = NetworkController();

  @override
  void initState() {
    super.initState();
    netController.checkInternetConnection(onInternetConnected: () {
      if (mounted) setState(() {});
      _initAction();
    }, onInternetDisconnected: () {
      if (mounted) setState(() {});
      _initAction();
    });
  }

  @override
  void dispose() {
    super.dispose();
    netController.listener.cancel();
  }

  void _initAction() async {
    final action = widget.action;
    if (action == 'login') {
      if (netController.hasInternet) {
        await AuthController.iniciarSesion((usuario) => _onSesionFound(usuario),
                () => _navigateTo(LoginScreen()));
        return;
      }
    }
    if (action == 'checkInternet') {
      if (netController.hasInternet) {
        Navigator.pop(context);
      }
    }
  }

  void _onSesionFound(Usuario usuario) {
    print('✅ _onSesionFound ejecutado con usuario: ${usuario.nombres}');

    if (!mounted) {
      print("⚠️ Widget no está montado, no puedo actualizar la UI.");
      return;
    }

    setState(() {
      UsuarioProvider.instance.usuarioActual = usuario;
    });
    _navigateTo(BottomNavBar());
  }

  void _navigateTo(Widget screen) {
    Future.delayed(
        Duration(seconds: 1),
        () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => screen),
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/casabike_logo.png', width: 250, height: 250,),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            if (!netController.hasInternet) ...[
              Text(
                'Parece que no tienes conexión a internet. Verifica tu conexión e inténtalo de nuevo',
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(
                height: 15,
              ),
              Row(
                children: [
                  Expanded(
                      child: OutlinedButton(
                    onPressed: netController.checkInternetConnection,
                    style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.all(16),
                        side: BorderSide(color: Colors.white)),
                    child: Text(
                      'Reintentar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ))
                ],
              )
            ]
          ],
        ),
      ),
    );
  }
}
