import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_theme.dart';
import '../state/app_scope.dart';

class _ArchivePhoto {
  const _ArchivePhoto(this.date, this.url, this.source, this.author, this.license, this.licenseUrl, this.ru, this.kk, this.en);
  final String date, url, source, author, license, licenseUrl, ru, kk, en;
}
class _ArchiveLink {
  const _ArchiveLink(this.date, this.ru, this.kk, this.en, this.url, this.source);
  final String date, ru, kk, en, url, source;
}

const _photos = <String, List<_ArchivePhoto>>{
  "cathedral": [
    _ArchivePhoto("1912", "https://upload.wikimedia.org/wikipedia/commons/e/e7/Ascension_Cathedral_in_Verny89.jpg", "https://commons.wikimedia.org/wiki/File:Ascension_Cathedral_in_Verny89.jpg", "Unknown photographer / Wikimedia Commons", "Public domain", "https://creativecommons.org/publicdomain/mark/1.0/", "Открытка с видом собора", "Собор бейнеленген ашықхат", "Postcard showing the cathedral"),
  ],
  "theatre": [
    _ArchivePhoto("2019", "https://upload.wikimedia.org/wikipedia/commons/6/64/Almaty_Opera_%26_Ballet_Theatre.jpg", "https://commons.wikimedia.org/wiki/File:Almaty_Opera_%26_Ballet_Theatre.jpg", "Davide Mauro", "CC BY-SA 4.0", "https://creativecommons.org/licenses/by-sa/4.0/", "Фасад театра", "Театрдың қасбеті", "Theatre facade"),
  ],
  "circus": [
    _ArchivePhoto("2002", "https://upload.wikimedia.org/wikipedia/commons/8/86/Almaty_Circus%2C_2002_New_Year%27s.jpg", "https://commons.wikimedia.org/wiki/File:Almaty_Circus%2C_2002_New_Year%27s.jpg", "Tore Khan", "CC BY 2.0", "https://creativecommons.org/licenses/by/2.0/", "Представление на арене (не фасад)", "Цирк аренасындағы қойылым (қасбет емес)", "Performance in the arena (not the facade)"),
  ],
  "auezov_theatre": [
    _ArchivePhoto("2012", "https://upload.wikimedia.org/wikipedia/commons/c/c0/Alma1095.JPG", "https://commons.wikimedia.org/wiki/File:Alma1095.JPG", "Igor Savin", "Public domain", "https://creativecommons.org/publicdomain/mark/1.0/", "Здание театра", "Театр ғимараты", "Theatre building"),
  ],
  "central_museum": [
    _ArchivePhoto("2009", "https://upload.wikimedia.org/wikipedia/commons/2/2f/%D0%A6%D0%B5%D0%BD%D1%82%D1%80%D0%B0%D0%BB%D1%8C%D0%BD%D1%8B%D0%B9_%D0%93%D0%BE%D1%81%D1%83%D0%B4%D0%B0%D1%80%D1%81%D1%82%D0%B2%D0%B5%D0%BD%D0%BD%D1%8B%D0%B9_%D0%BC%D1%83%D0%B7%D0%B5%D0%B9_%D0%A0%D0%B5%D1%81%D0%BF%D1%83%D0%B1%D0%BB%D0%B8%D0%BA%D0%B8_%D0%9A%D0%B0%D0%B7%D0%B0%D1%85%D1%81%D1%82%D0%B0%D0%BD.JPG", "https://commons.wikimedia.org/wiki/File:%D0%A6%D0%B5%D0%BD%D1%82%D1%80%D0%B0%D0%BB%D1%8C%D0%BD%D1%8B%D0%B9_%D0%93%D0%BE%D1%81%D1%83%D0%B4%D0%B0%D1%80%D1%81%D1%82%D0%B2%D0%B5%D0%BD%D0%BD%D1%8B%D0%B9_%D0%BC%D1%83%D0%B7%D0%B5%D0%B9_%D0%A0%D0%B5%D1%81%D0%BF%D1%83%D0%B1%D0%BB%D0%B8%D0%BA%D0%B8_%D0%9A%D0%B0%D0%B7%D0%B0%D1%85%D1%81%D1%82%D0%B0%D0%BD.JPG", "Tisoiso", "CC BY-SA 3.0", "https://creativecommons.org/licenses/by-sa/3.0/", "Фасад музея", "Музейдің қасбеті", "Museum facade"),
    _ArchivePhoto("2012", "https://upload.wikimedia.org/wikipedia/commons/4/41/Central_State_Museum_of_the_Republic_of_Kazakhstan.jpg", "https://commons.wikimedia.org/wiki/File:Central_State_Museum_of_the_Republic_of_Kazakhstan.jpg", "Interfase", "Public domain", "https://creativecommons.org/publicdomain/mark/1.0/", "Здание музея", "Музей ғимараты", "Museum building"),
  ],
  "hotel_kazakhstan": [
    _ArchivePhoto("≤ 2015", "https://upload.wikimedia.org/wikipedia/commons/8/85/%D0%93%D0%BE%D1%81%D1%82%D0%B8%D0%BD%D0%B8%D1%86%D0%B0_%22%D0%9A%D0%B0%D0%B7%D0%B0%D1%85%D1%81%D1%82%D0%B0%D0%BD%22_%28%D0%90%D0%BB%D0%BC%D0%B0%D1%82%D1%8B%29_-_panoramio_%281%29.jpg", "https://commons.wikimedia.org/wiki/File:%D0%93%D0%BE%D1%81%D1%82%D0%B8%D0%BD%D0%B8%D1%86%D0%B0_%22%D0%9A%D0%B0%D0%B7%D0%B0%D1%85%D1%81%D1%82%D0%B0%D0%BD%22_%28%D0%90%D0%BB%D0%BC%D0%B0%D1%82%D1%8B%29_-_panoramio_%281%29.jpg", "Николай Максимович", "CC BY 3.0", "https://creativecommons.org/licenses/by/3.0/", "Опубликовано в 2015 году; дата съёмки не уточнена", "2015 жылы жарияланған; түсірілген күні белгісіз", "Published in 2015; capture date unspecified"),
  ],
  "republic_palace": [
    _ArchivePhoto("2022", "https://upload.wikimedia.org/wikipedia/commons/d/de/Palace_of_the_Republic%2C_Almaty_2022.jpg", "https://commons.wikimedia.org/wiki/File:Palace_of_the_Republic%2C_Almaty_2022.jpg", "DS28", "CC BY-SA 4.0", "https://creativecommons.org/licenses/by-sa/4.0/", "Дворец после реконструкции", "Қайта жөндеуден кейінгі сарай", "Palace after renovation"),
  ],
  "sats_theatre": [
    _ArchivePhoto("2007", "https://upload.wikimedia.org/wikipedia/commons/e/e8/E8570-Almaty-Sats-Theater.jpg", "https://commons.wikimedia.org/wiki/File:E8570-Almaty-Sats-Theater.jpg", "Vmenkov", "CC BY-SA 2.5", "https://creativecommons.org/licenses/by-sa/2.5/", "Здание театра", "Театр ғимараты", "Theatre building"),
  ],
};

const _sources = <String, List<_ArchiveLink>>{
  "cathedral": [
    _ArchiveLink("1909–1917 / 1906", "Собор: исторические снимки и открытки", "Собор: тарихи суреттер мен ашықхаттар", "Cathedral: historical photos and postcards", "https://thisiskazakhstan.kz/en/cities-regions/cities/almaty-ascension-cathedral-then-and-now/", "This is Kazakhstan"),
  ],
  "theatre": [
    _ArchiveLink("1984", "Архивный вид театра", "Театрдың мұрағаттық көрінісі", "Archival view of the theatre", "https://ru.sputnik.kz/20160920/191968.html", "Sputnik / Юрий Куйдин"),
  ],
  "circus": [
    _ArchiveLink("1971", "Строительство цирка", "Цирктің құрылысы", "Circus under construction", "https://tengrinews.kz/mixnews/nlo-novoy-ploschadi-upryamaya-pensionerka-ogorodyi-saina-390707/", "Tengrinews / Владимир Шургаев"),
  ],
  "auezov_theatre": [
    _ArchiveLink("1970", "Прежнее здание театра (другой адрес)", "Театрдың бұрынғы ғимараты (басқа мекенжай)", "Former theatre building (different address)", "https://etoretro.ru/pic76461.htm", "ЭтоРетро / Б. Подгорный"),
    _ArchiveLink("2002 / 2014", "Сравнение нынешнего здания в разные годы", "Қазіргі ғимараттың әр жылдағы көрінісі", "Current building at different dates", "https://yvision.kz/post/puteshestvie-iz-almaty-v-alma-atu-411383", "Yvision"),
  ],
  "central_museum": [
    _ArchiveLink("1985", "Музей в подборке старых фотографий", "Музейдің ескі суреттер топтамасындағы көрінісі", "Museum in a historical photo collection", "https://yvision.kz/post/staraya-alma-ata-821085", "Yvision"),
  ],
  "hotel_kazakhstan": [
    _ArchiveLink("1970–1980-е", "Гостиница в подборке советских фотографий", "Қонақ үйдің кеңестік кезеңдегі суреттері", "Hotel in a Soviet-era photo collection", "https://prg.kz/document/?doc_id=31434391", "PRG"),
  ],
  "kok_tobe_tower": [
    _ArchiveLink("1979", "Строительство телебашни", "Телемұнараның құрылысы", "TV tower under construction", "https://www.inform.kz/amp/kak-stroilas-telebashnya-kok-tobe-odin-iz-simvolov-almati-a09b60", "Kazinform / С. Рябоконь"),
  ],
  "republic_palace": [
    _ArchiveLink("1974–1975", "Дворец имени Ленина", "Ленин атындағы сарай", "Former Lenin Palace", "https://russiainphoto.ru/photos/372862/", "История России в фотографиях"),
  ],
  "sats_theatre": [
    _ArchiveLink("1986", "Дворец культуры АХБК (нынешнее здание театра)", "АХБК мәдениет сарайы (қазіргі театр ғимараты)", "Former textile mill palace of culture (current theatre building)", "https://www.kettik.kz/?p=28561", "KETTIK / ГЖИ Алма-Ата"),
  ],
  "schoolchildren_palace": [
    _ArchiveLink("1994–1995", "Открытка с Дворцом школьников (ориентировочная дата)", "Оқушылар сарайы бейнеленген ашықхат (шамамен)", "Postcard showing the Schoolchildren’s Palace (approximate date)", "https://etoretro.ru/pic76460.htm", "ЭтоРетро / Алматы 1995"),
  ],
};

class HistoricalGallery extends StatelessWidget {
  const HistoricalGallery({super.key, required this.landmarkId});
  final String landmarkId;

  Future<void> _open(BuildContext context, String url) async {
    final state = AppScope.of(context);
    final message = state.t('Не удалось открыть ссылку', 'Сілтемені ашу мүмкін болмады', 'Could not open the link');
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).t;
    final photos = _photos[landmarkId] ?? const <_ArchivePhoto>[];
    final sources = _sources[landmarkId] ?? const <_ArchiveLink>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t('Историческая галерея', 'Тарихи галерея', 'Historical gallery'),
        style: const TextStyle(color: gold, fontSize: 23, fontWeight: FontWeight.w800)),
      const SizedBox(height: 8),
      Text(t('Даты относятся к снимкам или публикациям, а не к выбранному событию. Для просмотра фото нужен интернет.',
        'Күндер таңдалған оқиғаға емес, суреттерге немесе жарияланымдарға қатысты. Суреттерді көру үшін интернет қажет.',
        'Dates refer to photos or publications, not the selected event. An internet connection is needed.'),
        style: const TextStyle(color: Colors.white70, height: 1.4)),
      const SizedBox(height: 16),
      for (final photo in photos) ...[
        Container(clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(color: panelBg, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withValues(alpha: .35))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AspectRatio(aspectRatio: 4/3, child: InkWell(
              onTap: () => showDialog<void>(context: context, builder: (dialogContext) => Dialog.fullscreen(
                child: Scaffold(appBar: AppBar(title: Text(photo.date)), body: Center(child: InteractiveViewer(
                  minScale: 1, maxScale: 5, child: Image.network(photo.url, fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Center(child: Text(t('Фото недоступно', 'Сурет қолжетімсіз', 'Photo unavailable')))),
                ))),
              )),
              child: Image.network(photo.url, fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator(color: gold)),
                errorBuilder: (_, __, ___) => Center(child: Padding(padding: const EdgeInsets.all(16), child: Text(t('Фото недоступно. Откройте источник ниже.', 'Сурет қолжетімсіз. Төмендегі дереккөзді ашыңыз.', 'Photo unavailable. Open the source below.'), textAlign: TextAlign.center))),
              ),
            )),
            Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(photo.date, style: const TextStyle(color: gold, fontSize: 24, fontWeight: FontWeight.bold)),
              Text(t(photo.ru, photo.kk, photo.en)),
              const SizedBox(height: 6),
              Text('${photo.author} · Wikimedia Commons · ${photo.license}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              Wrap(spacing: 8, children: [
                TextButton.icon(onPressed: () => _open(context, photo.source), icon: const Icon(Icons.open_in_new, size: 16), label: Text(t('Оригинал', 'Түпнұсқа', 'Original'))),
                TextButton(onPressed: () => _open(context, photo.licenseUrl), child: Text(t('Лицензия', 'Лицензия', 'License'))),
              ]),
            ])),
          ]),
        ),
        const SizedBox(height: 16),
      ],
      Text(t('Архивные источники', 'Мұрағаттық дереккөздер', 'Archive sources'), style: const TextStyle(color: gold, fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(t('Эти снимки доступны на сайтах-источниках. Право на их копирование не подтверждено.', 'Бұл суреттер дереккөз сайттарында қолжетімді. Оларды көшіру құқығы расталмаған.', 'These images are available on their source sites. Reuse permission has not been verified.'), style: const TextStyle(color: Colors.white70, height: 1.4)),
      const SizedBox(height: 10),
      for (final item in sources) ...[
        Card(color: panelBg, child: ListTile(
          leading: const Icon(Icons.history, color: gold),
          title: Text(t(item.ru, item.kk, item.en)),
          subtitle: Text('${item.date} · ${item.source}'),
          trailing: const Icon(Icons.open_in_new, color: gold),
          onTap: () => _open(context, item.url),
        )),
        const SizedBox(height: 6),
      ],
    ]);
  }
}
