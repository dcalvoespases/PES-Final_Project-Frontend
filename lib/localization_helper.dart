import 'package:flutter/widgets.dart';
import 'l10n/app_localizations.dart';

String translateKey(BuildContext context, String key) {
  final loc = AppLocalizations.of(context)!;
  switch (key) {
    case 'site_contenedor':
      return loc.siteContenedor;
    case 'site_deixalleria':
      return loc.siteDeixalleria;
    case 'site_punto_limpio':
      return loc.sitePuntoLimpio;
    case 'product_plastico':
      return loc.productPlastico;
    case 'product_vidrio':
      return loc.productVidrio;
    case 'product_papel':
      return loc.productPapel;
    default:
      return key;
  }
}
