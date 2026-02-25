import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ExchangeRate.dart';
import 'MoneyBox.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Exchange Rate App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'อัตราแลกเปลี่ยนสกุลเงิน(poomin3516)'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late ExchangeRate dataFromAPI;

  Future<ExchangeRate> getExchangeRate() async {
    var url = "https://open.er-api.com/v6/latest/THB";
    var response = await http.get(Uri.parse(url));

    dataFromAPI = exchangeRateFromJson(response.body);
    return dataFromAPI;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<ExchangeRate>(
        future: getExchangeRate(),
        builder: (BuildContext context, AsyncSnapshot<ExchangeRate> snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return const Center(child: Text("เกิดข้อผิดพลาด"));
            }

            var result = snapshot.data!;
            double money = 100; // 1 THB

            //  คำนวณ 1 USD = ? THB
            double usdToThb = 1 / result.rates["USD"]!;

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  // 1 THB
                  MoneyBox("THB", money, Colors.green, 100),
                  const SizedBox(height: 5),

                  // USD
                  MoneyBox(
                    "USD",
                    (money * result.rates["USD"]!).toDouble(),
                    Colors.red,
                    100,
                  ),
                  const SizedBox(height: 5),

                  // JPY
                  MoneyBox(
                    "JPY",
                    (money * result.rates["JPY"]!).toDouble(),
                    Colors.orange,
                    100,
                  ),
                  const SizedBox(height: 5),

                  // KRW
                  MoneyBox(
                    "KRW",
                    (money * result.rates["KRW"]!).toDouble(),
                    Colors.purple,
                    100,
                  ),
                  const SizedBox(height: 5),

                  //  1 USD = ? THB
                  MoneyBox("1 USD = THB", usdToThb, Colors.teal, 100),
                ],
              ),
            );
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
