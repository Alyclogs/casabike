import 'package:taller/views/components/bottom_navbar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/cita.dart';
import 'components/utils.dart';

class SuccessPage extends StatelessWidget {
  final Cita cita;
  const SuccessPage({super.key, required this.cita});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              color: Theme.of(context).primaryColor,
              size: 72,
            ),
            SizedBox(
              height: 20,
            ),
            Text("Tu cita fue agendada correctamente"),
            SizedBox(
              height: 15,
            ),
            Text(cita.id, style: TextStyle(fontSize: 42, color: Theme.of(context).primaryColor),),
            SizedBox(
              height: 56,
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => BottomNavBar()));
                  },
                  style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor),
                  child: Text("Regresar al inicio")),
            ),
            SizedBox(
              height: 15,
            ),
            /*
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                  onPressed: () async {
                    if (await canLaunchUrl(pdfUrl)) {
                      await launchUrl(pdfUrl);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent),
                  icon: Icon(Icons.picture_as_pdf, color: Theme.of(context).primaryColor,),
                  label: Text("Descargar pdf")),
            ),
             */
          ],
        ),
      ),
    );
  }
}
