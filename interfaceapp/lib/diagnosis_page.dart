import 'package:flutter/material.dart';
import 'results.dart';
import 'models/skin_condition.dart';
import 'condition_details_page.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

void main()=>runApp(MaterialApp(
  home: DiagnosisScreen(details: {"Hello":"yeah"}),
));

class DiagnosisScreen extends StatefulWidget {
  final Map<String,dynamic> details;
  const DiagnosisScreen({required this.details});

  @override
  State<DiagnosisScreen> createState() => _DiagnosisScreenState();
}

class _DiagnosisScreenState extends State<DiagnosisScreen> {

  @override
  void initState() {
    super.initState();
    print(widget.details.toString());
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF9575CD),
        title: const Text(
          'Diagnosis',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const FaIcon(FontAwesomeIcons.arrowLeft, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Diagnosis Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your diagnosis is in',
                    style: TextStyle(
                      color: Color(0xFF171111),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Dermatologia has diagnosed you with ${widget.details["predicted"]}. with ${widget.details["others"][widget.details["predicted"]]}% probability.',
                    style: TextStyle(
                      color: Color(0xFF171111),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Next Steps Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF4F0F0),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      // Navigate to ResultsPage and pass detectedCondition
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ResultsPage(detectedCondition: widget.details),
                        ),
                      );
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_forward, color: Color(0xFF171111), size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Advice',
                          style: TextStyle(
                            color: Color(0xFF171111),
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // See More Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Navigate directly to ConditionDetailsPage and pass detectedCondition
                        Navigator.of(context).pushNamed("diagnosis2",arguments: widget.details["others"]);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF603FeF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Other possible conditions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
