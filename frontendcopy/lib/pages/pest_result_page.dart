// FULL FINAL CODE — MULTILINGUAL + GRADIENT CARDS + CENTERED PDF

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:smartpest/utils/app_text.dart' show AppText;

import '../components/smartpest_appbar.dart';
import '../providers/language_provider.dart';
import 'package:lottie/lottie.dart';

class PestResultPage extends StatefulWidget {
  final String pestName;
  final double confidence;
  final String imageUrl;

  const PestResultPage({
    super.key,
    required this.pestName,
    required this.confidence,
    required this.imageUrl,
  });

  @override
  State<PestResultPage> createState() => _PestResultPageState();
}

class _PestResultPageState extends State<PestResultPage> {
  Map<String, dynamic>? pestData;
  static const String baseUrl = "http://192.168.1.5:8000";

  @override
  void initState() {
    super.initState();
    loadPestData();
  }

  Future<void> loadPestData() async {
    final jsonString =
        await rootBundle.loadString('assets/pest_info.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);

    String normalize(String s) {
      return s
          .toLowerCase()
          .replaceAll("_", " ")
          .replaceAll("-", " ")
          .replaceAll(RegExp(r'\s+'), " ")
          .trim();
    }

    final normalizedName = normalize(widget.pestName);
    Map<String, dynamic>? found;

    jsonData.forEach((key, value) {
      if (normalize(key) == normalizedName ||
          normalize(value["common_name"]?["en"] ?? "") ==
              normalizedName) {
        found = value;
      }
    });

    setState(() {
      pestData = found;
    });
  }

  String getText(Map<String, dynamic>? field, String lang) {
    if (field == null) return "Not Available";
    return field[lang] ?? field["en"] ?? "Not Available";
  }

  List<String> getList(Map<String, dynamic>? field, String lang) {
    if (field == null) return [];
    return List<String>.from(field[lang] ?? field["en"] ?? []);
  }

  // ================= PDF =================

  Future<void> generatePDF(String lang) async {
    if (pestData == null) return;

    final pdf = pw.Document();

    pw.Font regularFont;
pw.Font boldFont;

if (lang == "hi") {
  regularFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSansDevanagari-Regular.ttf"),
  );
  boldFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSansDevanagari-Bold.ttf"),
  );
} else if (lang == "te") {
  regularFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSansTelugu-Regular.ttf"),
  );
  boldFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSansTelugu-Bold.ttf"),
  );
} else {
  regularFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSans-Regular.ttf"),
  );
  boldFont = pw.Font.ttf(
    await rootBundle.load(
        "assets/fonts/NotoSans-Bold.ttf"),
  );
}

    final logo =
        await imageFromAssetBundle('assets/images/pest_spray.png');

    final displayUrl = widget.imageUrl.startsWith("http")
        ? widget.imageUrl
        : "$baseUrl${widget.imageUrl}";

    pw.ImageProvider? pestImg;
    try {
      pestImg = await networkImage(displayUrl);
    } catch (_) {}

    final chemicals =
        pestData?["management"]?["chemical_control"] as List?;

    pdf.addPage(
  pw.MultiPage(
    pageTheme: pw.PageTheme(
      margin: const pw.EdgeInsets.all(30),
      theme: pw.ThemeData.withFont(
        base: regularFont,
        bold: boldFont,
      ),
    ),
    build: (context) => [
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [

          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    AppText.getByLang(lang, "detection_report"),
                    style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 20,
                        color: PdfColors.green800),
                  ),
                  pw.Text(
                    AppText.getByLang(lang, "generated_by"),
                  ),
                ],
              ),
              pw.Container(
                  width: 60, height: 60, child: pw.Image(logo)),
            ],
          ),

          pw.Divider(color: PdfColors.green800),

          if (pestImg != null)
            pw.Center(
              child: pw.Container(
                height: 200,
                width: 300,
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                      color: PdfColors.green, width: 2),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Image(
                  pestImg,
                  fit: pw.BoxFit.contain,
                ),
              ),
            ),

          pw.SizedBox(height: 15),

          pw.Text(
            widget.pestName
                .replaceAll("_", " ")
                .toUpperCase(),
            style: pw.TextStyle(
                font: boldFont, fontSize: 16),
          ),

          pw.SizedBox(height: 10),

          buildPdfSection(
              AppText.getByLang(lang, "scientific_name"),
              pestData?["scientific_name"] ?? "",
              boldFont),

          buildPdfSection(
              AppText.getByLang(lang, "description"),
              getText(pestData?["identification_features"], lang),
              boldFont),

          buildPdfSection(
              AppText.getByLang(lang, "life_cycle"),
              getText(pestData?["life_cycle_summary"], lang),
              boldFont),

          buildPdfSection(
              AppText.getByLang(lang, "symptoms"),
              getText(pestData?["symptoms_of_damage"], lang),
              boldFont),

          buildPdfSection(
              AppText.getByLang(lang, "economic_importance"),
              getText(pestData?["economic_importance"], lang),
              boldFont),

          pw.SizedBox(height: 15),

          pw.Text(
            AppText.getByLang(lang, "recommended_pesticides"),
            style: pw.TextStyle(
                font: boldFont,
                fontSize: 14,
                color: PdfColors.green800),
          ),

          pw.SizedBox(height: 8),

          if (chemicals != null && chemicals.isNotEmpty)
            pw.Table(
              border: pw.TableBorder.all(
                  color: PdfColors.green700),
              children: [
                pw.TableRow(
                  decoration:
                      const pw.BoxDecoration(
                          color: PdfColors.green100),
                  children: [
                    tableHeader(
                        AppText.getByLang(lang, "name"),
                        boldFont),
                    tableHeader(
                        AppText.getByLang(lang, "dosage"),
                        boldFont),
                    tableHeader(
                        AppText.getByLang(lang, "mode_of_action"),
                        boldFont),
                  ],
                ),
                ...chemicals.map(
                  (chem) => pw.TableRow(
                    children: [
                      tableCell(
                          chem["insecticide_name"] ?? "N/A",
                          regularFont),
                      tableCell(
                          chem["dosage_per_litre"] ?? "N/A",
                          regularFont),
                      tableCell(
                          chem["mode_of_action"]?[lang] ??
                              chem["mode_of_action"]?["en"] ??
                              "N/A",
                          regularFont),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    ],
  ),
);

    await Printing.layoutPdf(
        onLayout: (format) => pdf.save());
  }

  pw.Widget buildPdfSection(
      String title, String content, pw.Font boldFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment:
            pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style: pw.TextStyle(
                  font: boldFont,
                  fontSize: 14,
                  color: PdfColors.green800)),
          pw.SizedBox(height: 4),
          pw.Text(content),
        ],
      ),
    );
  }

  pw.Widget tableHeader(String text, pw.Font boldFont) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: pw.TextStyle(font: boldFont)),
    );
  }

  pw.Widget tableCell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text,
          style: pw.TextStyle(font: font)),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {
    final lang =
        context.watch<LanguageProvider>().currentLang;

    final displayUrl = widget.imageUrl.startsWith("http")
        ? widget.imageUrl
        : "$baseUrl${widget.imageUrl}";
    
    // ⭐ NO PEST DETECTED ANIMATION
if (widget.pestName.toLowerCase() == "not a pest" ||
    widget.pestName.toLowerCase() == "no pest detected") {
  return Scaffold(
    appBar: SmartPestAppBar(
      title: AppText.get(context, "pest_information"),
    ),
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 139, 178, 133),
            Color.fromARGB(255, 49, 97, 49)
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              "assets/empty.json",
              height: 220,
            ),
            const SizedBox(height: 20),
            Text(
              "No Pest Detected",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Try uploading a clear pest image.",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

    return Scaffold(
      appBar: SmartPestAppBar(
        title: AppText.get(context, "pest_information"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 139, 178, 133),
              Color.fromARGB(255, 49, 97, 49)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: pestData == null
            ? const Center(
                child: CircularProgressIndicator(
                    color: Colors.white))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white
                                  .withOpacity(0.7)),
                        ),
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(12),
                          child: Image.network(
                            displayUrl,
                            height: 230,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      widget.pestName
                          .replaceAll("_", " ")
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    _sectionCard(
                      title:
                          AppText.get(context, "scientific_name"),
                      children: [
                        Text(
                          pestData?["scientific_name"] ?? "",
                          style: const TextStyle(
                              color: Colors.black),
                        ),
                      ],
                    ),

                    _sectionCard(
                      title:
                          AppText.get(context, "description"),
                      children: [
                        Text(
                          getText(
                              pestData?["identification_features"],
                              lang),
                          style: const TextStyle(
                              color: Colors.black),
                        ),
                      ],
                    ),

                    _sectionCard(
                      title: AppText.get(
                          context, "recommended_pesticides"),
                      children: [
                        _chemicalCards(lang),
                      ],
                    ),

                    _sectionCard(
                      title:
                          AppText.get(context, "affected_crops"),
                      children: getList(
                              pestData?["affected_crops"],
                              lang)
                          .map(
                            (e) => Padding(
                              padding:
                                  const EdgeInsets.only(
                                      bottom: 4),
                              child: Text(
                                "• $e",
                                style: const TextStyle(
                                    color: Colors.black),
                              ),
                            ),
                          )
                          .toList(),
                    ),

                    _sectionCard(
                      title: AppText.get(context, "symptoms"),
                      children: [
                        Text(
                          getText(
                              pestData?["symptoms_of_damage"],
                              lang),
                          style: const TextStyle(
                              color: Colors.black),
                        ),
                      ],
                    ),

                    _sectionCard(
                      title:
                          AppText.get(context, "life_cycle"),
                      children: [
                        Text(
                          getText(
                              pestData?["life_cycle_summary"],
                              lang),
                          style: const TextStyle(
                              color: Colors.black),
                        ),
                      ],
                    ),

                    _sectionCard(
                      title: AppText.get(
                          context, "economic_importance"),
                      children: [
                        Text(
                          getText(
                              pestData?["economic_importance"],
                              lang),
                          style: const TextStyle(
                              color: Colors.black),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            generatePDF(lang),
                        icon: const Icon(Icons.download,
                            color: Colors.white),
                        label: Text(
                          AppText.get(
                              context, "download_pdf"),
                          style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white),
                        ),
                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color.fromARGB(
                                  255, 1, 65, 12),
                          padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 34,
                                  vertical: 14),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                                    14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                vertical: 10, horizontal: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 19, 125, 56),
                  Color.fromARGB(255, 48, 135, 86),
                ],
              ),
              borderRadius:
                  BorderRadius.vertical(
                      top: Radius.circular(14)),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color.fromARGB(
                  255, 162, 198, 159),
              borderRadius:
                  BorderRadius.vertical(
                      bottom: Radius.circular(14)),
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chemicalCards(String lang) {
    final chemicals =
        pestData?["management"]?["chemical_control"]
            as List?;

    if (chemicals == null || chemicals.isEmpty) {
      return Text(
        AppText.get(context, "no_chemical_control"),
        style: const TextStyle(
            color: Colors.black),
      );
    }

    return Column(
      children: chemicals.map((chem) {
        return Container(
          margin:
              const EdgeInsets.symmetric(
                  vertical: 8),
          padding:
              const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color.fromARGB(
                255, 156, 208, 161),
            borderRadius:
                BorderRadius.circular(12),
            border: Border.all(
                color:
                    Colors.green.shade900),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                "${AppText.get(context, "name")}: ${chem["insecticide_name"]}",
                style: const TextStyle(
                    color: Colors.black,
                    fontWeight:
                        FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                "${AppText.get(context, "dosage")}: ${chem["dosage_per_litre"]}",
                style: const TextStyle(
                    color: Colors.black),
              ),
              const SizedBox(height: 4),
              Text(
                "${AppText.get(context, "mode_of_action")}: ${chem["mode_of_action"]?[lang] ?? chem["mode_of_action"]?["en"] ?? "N/A"}",
                style: const TextStyle(
                    color: Colors.black),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}