import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

class BOUserManualPage extends StatefulWidget {
  const BOUserManualPage({Key? key}) : super(key: key);

  @override
  State<BOUserManualPage> createState() => _BOUserManualPageState();
}

class _BOUserManualPageState extends State<BOUserManualPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                const SizedBox(height: 2),
                // TradeFast Logo
                Image.asset(
                  'assets/images/Tradefast_Logo_With_royal.png',
                  height: 300,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 6),
                // Download Manual Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD3D3D3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        const String url =
                            'https://royalcapitalbd.com/tradefast';
                        try {
                          bool launched = await launchUrlString(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                          if (!launched) {
                            throw 'Could not launch $url';
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not open link: $url'),
                              ),
                            );
                          }
                        }
                      },
                      /* onPressed: () async {
                        try {
                          // Copy PDF from assets to temporary directory
                          final tempDir = await getTemporaryDirectory();
                          final tempFile = File(
                            '${tempDir.path}/Ticket_Thai.pdf',
                          );

                          if (!mounted) return;

                          // Read PDF from assets
                          final byteData = await DefaultAssetBundle.of(
                            context,
                          ).load('assets/images/Ticket_Thai.pdf');

                          // Write to temporary file
                          await tempFile.writeAsBytes(
                            byteData.buffer.asUint8List(),
                            flush: true,
                          );

                          if (!mounted) return;

                          // Open PDF viewer page
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  PDFViewerScreen(filePath: tempFile.path),
                            ),
                          );
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error opening PDF: $e')),
                            );
                          }
                        }
                      },*/
                      child: const Text(
                        'Download Manual',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // What to do after opening BO Account Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD3D3D3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        // TODO: Implement action

                        const String url =
                            'https://royalcapitalbd.com/tradefast';
                        try {
                          bool launched = await launchUrlString(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                          if (!launched) {
                            throw 'Could not launch $url';
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not open link: $url'),
                            ),
                          );
                        }
                      },
                      child: const Text(
                        'What to do after opening BO Account',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Column(
              children: [
                // TF Logo
                Image.asset(
                  'assets/images/tradeFast.png',
                  height: 100,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 16),
                // App Store Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/googlePlay.png', height: 100),
                    const SizedBox(width: 16),
                    Image.asset('assets/images/appStore.png', height: 44),
                  ],
                ),
                const SizedBox(height: 8),
                // Website Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD3D3D3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        const String url =
                            'https://royalcapitalbd.com/tradefast';
                        try {
                          bool launched = await launchUrlString(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                          if (!launched) {
                            throw 'Could not launch $url';
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not open link: $url'),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text(
                        'royalcapitalbd.com/tradefast',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Go to Starting Page Button
                /* Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignUpScreen(
                              title: AppConstants.registrationTitle,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Go to Sign-Up Screen',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),*/
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PDFViewerScreen extends StatefulWidget {
  final String filePath;

  const PDFViewerScreen({Key? key, required this.filePath}) : super(key: key);

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  late PdfController _pdfController;
  int _currentPage = 1;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    _initializePdf();
  }

  Future<void> _initializePdf() async {
    try {
      _pdfController = PdfController(
        document: PdfDocument.openFile(widget.filePath),
      );
      final document = await PdfDocument.openFile(widget.filePath);
      setState(() {
        _totalPages = document.pagesCount;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading PDF: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _pdfController.dispose();
    super.dispose();
  }

  Future<void> _previousPage() async {
    if (_currentPage > 1) {
      await _pdfController.previousPage(
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 300),
      );
      setState(() => _currentPage--);
    }
  }

  Future<void> _nextPage() async {
    if (_currentPage < _totalPages) {
      await _pdfController.nextPage(
        curve: Curves.easeInOut,
        duration: const Duration(milliseconds: 300),
      );
      setState(() => _currentPage++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BO User Manual'),
        backgroundColor: const Color(0xFF5B8C87),
        elevation: 0,
      ),
      body: _totalPages == 0
          ? const Center(child: CircularProgressIndicator())
          : PdfView(
              controller: _pdfController,
              onPageChanged: (page) {
                setState(() => _currentPage = page);
              },
            ),
      bottomNavigationBar: _totalPages == 0
          ? null
          : BottomAppBar(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: _currentPage > 1 ? _previousPage : null,
                      child: const Text('Previous'),
                    ),
                    Text(
                      'Page $_currentPage of $_totalPages',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _currentPage < _totalPages ? _nextPage : null,
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
