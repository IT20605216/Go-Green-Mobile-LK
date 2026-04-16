import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gogreen/core/utils/app_bar.dart';
import 'package:gogreen/screen/function_3/notification_center.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;

class CommunityEngagementScreen extends StatefulWidget {
  const CommunityEngagementScreen({Key? key}) : super(key: key);

  @override
  _CommunityEngagementScreenState createState() =>
      _CommunityEngagementScreenState();
}

class _CommunityEngagementScreenState extends State<CommunityEngagementScreen> {
  List<Map<String, dynamic>> leaderboardData = [];
  List<int> taskCounts = List.filled(7, 0);
  final Color primaryColor = Colors.green;
  double totalWasteAmount = 0;
  double totalCleanedArea = 0;
  double pollutionReduction = 0;
  bool isLoading = true;
  Map<String, double> forecastData = {};
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  bool isRefreshing = false;
  String? get mlIP => dotenv.env['MLIP']?.isEmpty ?? true
      ? dotenv.env['DEFAULT_IP']
      : dotenv.env['MLIP'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (isRefreshing) return;

    setState(() {
      isRefreshing = true;
      isLoading = true;
    });

    try {
      // Show a loading snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: const Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 2,
                ),
              ),
              SizedBox(width: 12),
              Text('Refreshing data...'),
            ],
          ),
          duration: Duration(seconds: 1),
        ),
      );

      // Fetch all data concurrently
      await Future.wait([
        fetchLeaderboardData(),
        fetchTaskCounts(),
        fetchTotalWasteAndArea(),
        fetchForecastData(),
      ]);

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data refreshed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error refreshing data: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error refreshing data. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isRefreshing = false;
          isLoading = false;
        });
      }
    }
  }

  Future<void> fetchLeaderboardData() async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('users')
        .orderBy('go_points', descending: true)
        .limit(10)
        .get();

    setState(() {
      leaderboardData = querySnapshot.docs
          .map((doc) => {
                'name': doc['name'],
                'imageUrl': doc['image_url'],
                'goPoints': doc['go_points'],
              })
          .toList();
    });
  }

  Future<void> fetchForecastData() async {
    try {
      final url = Uri.parse('http://${mlIP}:8000/forecast-clean-count');
      final response = await http.get(
        url,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 10)); // Add timeout

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        final predictions = result['Prediction'] as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            forecastData = predictions
                .map((key, value) => MapEntry(key, (value as num).toDouble()));
          });
        }
      } else {
        print('Failed to fetch forecast data: ${response.statusCode}');
        throw Exception('Failed to fetch forecast data');
      }
    } catch (e) {
      print('Error fetching forecast data: $e');
      throw e; // Rethrow to be caught by the main error handler
    }
  }

  Future<void> predictPollutionReduction() async {
    try {
      final url = Uri.parse('http://${mlIP}:8000/predict-polution-reduction');
      final response = await http
          .post(
            url,
            headers: {
              'accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'input_list': [totalWasteAmount, totalCleanedArea]
            }),
          )
          .timeout(const Duration(seconds: 10)); // Add timeout

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            pollutionReduction = double.tryParse(result['output'] ?? '0') ?? 0;
          });
        }
      } else {
        print('Failed to predict pollution reduction: ${response.statusCode}');
        throw Exception('Failed to predict pollution reduction');
      }
    } catch (e) {
      print('Error predicting pollution reduction: $e');
      throw e; // Rethrow to be caught by the main error handler
    }
  }

  Future<void> fetchTotalWasteAndArea() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('tasks').get();

      double wasteAmount = 0;
      double cleanedArea = 0;

      for (var doc in querySnapshot.docs) {
        wasteAmount += (doc['waste_amount'] as num?)?.toDouble() ?? 0;
        cleanedArea += (doc['area_size'] as num?)?.toDouble() ?? 0;
      }

      setState(() {
        totalWasteAmount = wasteAmount;
        totalCleanedArea = cleanedArea;
      });

      await predictPollutionReduction();
    } catch (e) {
      print('Error fetching total waste and area: $e');
    }
  }

  Future<void> fetchTaskCounts() async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 6));

    for (int i = 0; i < 7; i++) {
      final day = sevenDaysAgo.add(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));

      final querySnapshot = await FirebaseFirestore.instance
          .collection('tasks')
          .where('completed_at', isGreaterThanOrEqualTo: day)
          .where('completed_at', isLessThan: nextDay)
          .get();

      setState(() {
        taskCounts[i] = querySnapshot.docs.length;
      });
    }
  }

  Future<bool> requestStoragePermission() async {
    if (await Permission.manageExternalStorage.isGranted) {
      return true;
    } else {
      final status = await Permission.manageExternalStorage.request();
      return status.isGranted;
    }
  }

  Future<void> generateAndOpenPdf() async {
    try {
      bool hasPermission = await requestStoragePermission();
      if (!hasPermission) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Storage permission is required to generate PDF')),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Generating PDF report...')),
      );

      final pdf = pw.Document();

      // Sort forecast data for better readability
      final sortedForecastData = forecastData.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              pw.Header(
                level: 0,
                child: pw.Text('Community Engagement Report',
                    style: pw.TextStyle(
                        fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),

              // Leaderboard Section
              pw.Header(level: 1, child: pw.Text('Leaderboard')),
              pw.Table.fromTextArray(
                context: context,
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                headerHeight: 25,
                cellHeight: 40,
                cellAlignment: pw.Alignment.centerLeft,
                data: <List<String>>[
                  <String>['Rank', 'Name', 'GO Points'],
                  ...leaderboardData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final user = entry.value;
                    return [
                      '${index + 1}',
                      user['name'],
                      user['goPoints'].toString(),
                    ];
                  }),
                ],
              ),
              pw.SizedBox(height: 20),

              // Environmental Impact Section
              pw.Header(level: 1, child: pw.Text('Environmental Impact')),
              pw.Table.fromTextArray(
                context: context,
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.grey300,
                ),
                headerHeight: 25,
                cellHeight: 40,
                cellAlignment: pw.Alignment.centerLeft,
                data: <List<String>>[
                  <String>['Day', 'Task Count'],
                  ...List.generate(7, (index) {
                    final day =
                        DateTime.now().subtract(Duration(days: 6 - index));
                    return [
                      DateFormat('yyyy-MM-dd').format(day),
                      taskCounts[index].toString()
                    ];
                  }),
                ],
              ),
              pw.SizedBox(height: 20),

              // Environmental Statistics Section
              pw.Header(level: 1, child: pw.Text('Environmental Statistics')),
              pw.Paragraph(
                text:
                    'Total Waste Collected: ${totalWasteAmount.toStringAsFixed(2)} kg\n'
                    'Total Area Cleaned: ${totalCleanedArea.toStringAsFixed(2)} m²\n'
                    'Pollution Reduction: ${pollutionReduction.toStringAsFixed(1)}%',
              ),
              pw.SizedBox(height: 20),

              // Cleaning Forecast Section
              pw.Header(level: 1, child: pw.Text('Cleaning Forecast')),
              if (sortedForecastData.isNotEmpty)
                pw.Table.fromTextArray(
                  context: context,
                  headerDecoration: const pw.BoxDecoration(
                    color: PdfColors.grey300,
                  ),
                  headerHeight: 25,
                  cellHeight: 40,
                  cellAlignment: pw.Alignment.centerLeft,
                  data: <List<String>>[
                    <String>['Date', 'Predicted Clean Count'],
                    ...sortedForecastData.map((entry) {
                      final date = DateFormat('yyyy-MM-dd')
                          .format(DateTime.parse(entry.key));
                      return [
                        date,
                        entry.value.toStringAsFixed(2),
                      ];
                    }).toList(),
                  ],
                )
              else
                pw.Paragraph(text: 'No forecast data available'),
            ];
          },
        ),
      );

      // Get the app's document directory
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/community_engagement_report.pdf');
      await file.writeAsBytes(await pdf.save());

      // Dismiss the loading snackbar
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      // Show success message with open option
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('PDF report generated successfully!'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () async {
              final result = await OpenFile.open(file.path);
              if (result.type != ResultType.done) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Could not open the PDF: ${result.message}'),
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      print('Error generating PDF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error generating PDF. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Community Engagement',
        leadingImage: null,
        actionImage: 'assets/icons/active.png',
        onLeadingPressed: () {
          print("Leading icon pressed");
        },
        onActionPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NotificationListScreen()),
          );
        },
      ),
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: _loadData,
        child: Stack(
          children: [
            if (isLoading)
              Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              ),
            if (!isLoading)
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildLeaderboard(),
                    _buildEnvironmentalImpact(),
                    _buildPollutionReduction(),
                    _buildCleaningForecast(),
                    _buildDownloadButton(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCleaningForecast() {
    if (forecastData.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedData = forecastData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Cleaning Forecast',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (isRefreshing)
              Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
              )
            else if (forecastData.isEmpty)
              const Center(
                child: Text('No forecast data available'),
              )
            else
              SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index % 5 == 0 && index < sortedData.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Transform.rotate(
                                  angle: 45 * 3.1415926535 / 180,
                                  child: Text(
                                    DateFormat('dd/MM').format(
                                        DateTime.parse(sortedData[index].key)),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: sortedData.length.toDouble() - 1,
                    minY: sortedData
                        .map((e) => e.value)
                        .reduce((a, b) => a < b ? a : b),
                    maxY: sortedData
                        .map((e) => e.value)
                        .reduce((a, b) => a > b ? a : b),
                    lineBarsData: [
                      LineChartBarData(
                        spots: sortedData.asMap().entries.map((entry) {
                          return FlSpot(
                              entry.key.toDouble(), entry.value.value);
                        }).toList(),
                        isCurved: true,
                        color: primaryColor,
                        dotData: FlDotData(show: false),
                        belowBarData: BarAreaData(
                            show: true, color: primaryColor.withOpacity(0.3)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollutionReduction() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.nature, color: primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Environmental Statistics',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem('Total Waste Collected',
                    '${totalWasteAmount.toStringAsFixed(2)} kg'),
                _buildStatItem('Total Area Cleaned',
                    '${totalCleanedArea.toStringAsFixed(2)} m²'),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Pollution Reduction',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 0,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      color: Colors.green,
                      value: pollutionReduction,
                      title: '${pollutionReduction.toStringAsFixed(1)}%',
                      radius: 100,
                      titleStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      color: Colors.red.withOpacity(0.3),
                      value: 100 - pollutionReduction,
                      title:
                          '${(100 - pollutionReduction).toStringAsFixed(1)}%',
                      radius: 100,
                      titleStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildLeaderboard() {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.leaderboard, color: primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Leaderboard',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 250,
            child: ListView.separated(
              itemCount: leaderboardData.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final user = leaderboardData[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(user['imageUrl']),
                    backgroundColor: Colors.grey[200],
                  ),
                  title: Text(user['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${user['goPoints']} GO',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnvironmentalImpact() {
    final maxTaskCount = taskCounts.reduce((a, b) => a > b ? a : b).toDouble();
    final effectiveMaxY =
        maxTaskCount > 0 ? maxTaskCount : 10; // Set a minimum maxY

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.eco, color: primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Environmental Impact',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: effectiveMaxY.toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              weekDays[value.toInt()],
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(7, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: taskCounts[index].toDouble(),
                          color: Colors.green,
                        )
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDownloadButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: ElevatedButton.icon(
        onPressed: generateAndOpenPdf,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        icon: const Icon(Icons.download, color: Colors.white),
        label: const Text(
          'Download Report (PDF)',
          style: TextStyle(
              fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
