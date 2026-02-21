import 'package:flutter/material.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:mongo_dart/mongo_dart.dart' as mongo;
import 'package:taller/models/providers/usuario_provider.dart';
import 'package:taller/models/user_motorcycle_data.dart';
import 'package:taller/views/components/moto_dropdown.dart';
import 'package:taller/views/components/utils.dart';
import 'package:taller/views/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final String action;
  const OnboardingScreen({super.key, required this.action});

  @override
  State<StatefulWidget> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String? tipoMotociclistaSeleccionado;
  String? tipoMotoSeleccionado;
  String? marcaSeleccionado;
  Map<String, dynamic>? modeloSeleccionado;

  Map<String, bool> tiposMotociclista = {
    "Uso diario": false,
    "Aficionado": false,
    "Viajero": false,
  };

  final Map<String, dynamic> tiposMoto = {
    "Scooter": {"image": "scooter.png", "seleccionado": false},
    "Utilitaria": {"image": "utilitaria.png", "seleccionado": false},
    "Cross": {"image": "cross.png", "seleccionado": false},
    "Deportiva": {"image": "deportiva.png", "seleccionado": false},
    "Chopper": {"image": "chopper.png", "seleccionado": false},
    "Viajera": {"image": "viajera.png", "seleccionado": false},
  };

  void _onIntroEnd(context) async {
    final datosExistentes = await UsuarioProvider.instance.getDatosDeMoto(
      UsuarioProvider.instance.usuarioActual,
    );

    if (datosExistentes == null) {
      if (tipoMotoSeleccionado != null &&
          tipoMotoSeleccionado != null &&
          marcaSeleccionado != null &&
          modeloSeleccionado != null) {

        final datosMoto = UserMotorcycleData(
          mongo.ObjectId(),
          UsuarioProvider.instance.usuarioActual.id,
          tipoMotociclistaSeleccionado!,
          tipoMotoSeleccionado!,
          marcaSeleccionado!,
          modeloSeleccionado!,
        );
        if (modeloSeleccionado!.containsKey("year")) datosMoto.anioFabricacion = modeloSeleccionado!["year"];

        await UsuarioProvider.instance.addDatosDeMoto(
          datosMoto
        );
      }
    }

    if (widget.action == 'register') {
      showMessenger(
        context,
        "Te has registrado correctamente. Por favor inicia sesión.",
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (_) => false,
      );
    } else {
      Navigator.pop(context);
    }
  }

  Widget _buildImage(
    String assetName, [
    double widht = 350,
    Color? color = Colors.black,
  ]) {
    return Image.asset('assets/$assetName', width: widht, color: color);
  }

  int _currentPage = 0;
  final int _totalPages = 3;
  final PageController _pageController = PageController();

  final dotsDecorator = DotsDecorator(
    size: Size(10.0, 10.0),
    color: Color(0xFFBDBDBD),
    activeSize: Size(22.0, 10.0),
    activeShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(25.0)),
    ),
  );

  void _goNext() {
    _pageController.animateToPage(
      (_pageController.page ?? 0).toInt() + 1,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  void _goBack() {
    _pageController.animateToPage(
      (_pageController.page ?? 0).toInt() - 1,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (_currentPage != _totalPages - 1)
            TextButton(onPressed: () => _onIntroEnd, child: Text("Saltar")),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                physics: ClampingScrollPhysics(),
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return buildCurrentPage();
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    _goBack();
                    setState(() {
                      _currentPage--;
                    });
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                DotsIndicator(
                  dotsCount: _totalPages,
                  position: _currentPage.toDouble(),
                  decorator: dotsDecorator,
                ),
                if (_currentPage == _totalPages - 1)
                  TextButton(
                    onPressed: () {
                      _onIntroEnd(context);
                    },
                    child: Text("Listo"),
                  )
                else
                  IconButton(
                    onPressed: () {
                      _goNext();
                      setState(() {
                        _currentPage++;
                      });
                    },
                    icon: Icon(
                      Icons.arrow_forward,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCurrentPage() {
    switch (_currentPage) {
      case 0:
        return _buildPage1();
      case 1:
        return _buildPage2();
      case 2:
        return _buildPage3();
      default:
        return _buildPage1();
    }
  }

  Widget _buildPage1() {
    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "¿Qué tipo de motociclista eres?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 32),
          _buildTipoMotociclista(
            "uso_diario.png",
            "Uso diario",
            "(Trabajo, movilidad en la ciudad)",
          ),
          _buildTipoMotociclista(
            "aficionado.png",
            "Aficionado",
            "(Salidas recreativas/ocasionales)",
          ),
          _buildTipoMotociclista(
            "viajero.png",
            "Viajero",
            "(Rutas largas, turismo en moto)",
          ),
        ],
      ),
    );
  }

  Widget _buildPage2() {
    final tiposList =
        tiposMoto.entries.map((entry) {
          return {
            "tipo": entry.key,
            "image": entry.value["image"],
            "seleccionado": entry.value["seleccionado"],
          };
        }).toList();

    return SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "¿Qué tipo de moto tienes?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          GridView.builder(
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: tiposList.length,
            itemBuilder: (context, index) {
              final element = tiposList[index];
              return _buildTipoMoto(element["image"], element["tipo"]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPage3() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Text(
            "¿Qué marca y modelo de moto?",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 32),
          MotoDropdownScreen(
            onSeleccionado: (marca, modelo) {
              setState(() {
                marcaSeleccionado = marca;
                modeloSeleccionado = modelo;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTipoMotociclista(String image, String tipo, String desc) {
    return GestureDetector(
      onTap: () {
        setState(() {
          tiposMotociclista.forEach((key, _) => tiposMotociclista[key] = false);
          tiposMotociclista[tipo] = true;
          tipoMotociclistaSeleccionado = tipo;
        });
        _goNext();
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 7),
        color:
            tiposMotociclista[tipo] == true
                ? Theme.of(context).primaryColor
                : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          leading: ClipRect(
            child: _buildImage(
              image,
              45,
              tiposMotociclista[tipo] == true ? Colors.white : null,
            ),
          ),
          title: Text.rich(
            TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: "$tipo ",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color:
                        tiposMotociclista[tipo] == true ? Colors.white : null,
                  ),
                ),
                TextSpan(
                  text: desc,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color:
                        tiposMotociclista[tipo] == true ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipoMoto(String image, String tipo) {
    return GestureDetector(
      onTap: () {
        print("on tap selected");
        setState(() {
          tiposMoto.forEach((key, _) => tiposMoto[key]["seleccionado"] = false);
          tiposMoto[tipo]["seleccionado"] = true;
          tipoMotoSeleccionado = tipo;
        });
        _goNext();
      },
      child: Card(
        color:
            tiposMoto[tipo]["seleccionado"] == true
                ? Theme.of(context).primaryColor
                : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRect(
              child: _buildImage(
                image,
                80,
                tiposMoto[tipo] == true ? Colors.white : null,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              tipo,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color:
                    tiposMoto[tipo]["seleccionado"] == true
                        ? Colors.white
                        : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
