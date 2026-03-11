import 'package:url_launcher/url_launcher.dart';

Future<void> launchPhone(String phoneNumber) async {
  final Uri url = Uri(scheme: 'tel', path: phoneNumber);
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
  }
}

Future<void> launchEmail(String email) async {
  final Uri url = Uri(
    scheme: 'mailto',
    path: email,
    queryParameters: {
      'subject': 'Support',
      'body': 'Hello, I need help',
    },
  );

  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not launch $email';
  }
}





Future<void> launchMap(String address) async {
  final Uri googleMapsUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$address");
  if (await canLaunchUrl(googleMapsUrl)) {
    await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not launch map for $address';
  }
}



