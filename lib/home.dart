import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // Properties
  late String currentDateTimeString; // 현재 시간을 포맷팅한 문자열
  DateTime now = DateTime.now(); // 현재 시간의 DateTime 객체
  DateTime? chosenDateTime; // CupertinoDatePicker로 선택된 시간

  late Timer _clockTimer; // 현재 시간 표시를 위한 타이머
  Timer? _colorTimer; // 색상 변경을 위한 타이머

  bool _isMatched = false; // 현재 시간과 선택 시간이 일치하는지 여부
  int _colorIndex = 0; // 배경색 인덱스

  final List<Color> _backColors = [
    Colors.white,
    Colors.amber,
    Colors.red,
    Colors.blue,
  ]; // 사용할 색상 리스트

  @override
  void initState() {
    super.initState();
    // 1. 초기 상태 설정
    currentDateTimeString = _formatDateTime(now, includeSeconds: true);
    chosenDateTime = now; // 초기 선택 시간을 현재 시간으로 설정

    // 2. 현재 시간을 갱신하는 타이머 시작 (1초마다)
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTimeAndCheckMatch();
    });

    // 3. 색상 변경 타이머 시작 (1초마다 - 일치하면 변경 시작)
    _startColorTimer();
  }

  // State가 해제될 때 타이머를 반드시 취소해야 합니다.
  @override
  void dispose() {
    _clockTimer.cancel();
    _colorTimer?.cancel();
    super.dispose();
  }

  // 현재 시간을 갱신하고 선택 시간과 일치하는지 확인
  void _updateTimeAndCheckMatch() {
    now = DateTime.now();
    currentDateTimeString = _formatDateTime(now, includeSeconds: true);
    
    // 선택된 시간이 null이 아니고, 현재 시간과 선택 시간이 "분" 단위까지 일치하는지 확인
    bool matched = chosenDateTime != null && _isTimeMinuteMatch(now, chosenDateTime!);

    // 일치 여부가 바뀌었으면 setState 호출
    if (_isMatched != matched) {
      setState(() {
        _isMatched = matched;
        // 일치하면 색상 변경 시작 (색상 타이머에서 처리)
      });
    } else {
      // 일치 여부 변화가 없더라도 초 단위 갱신을 위해 setState 호출
      setState(() {});
    }
  }

  // 분 단위 일치 여부 확인 함수
  bool _isTimeMinuteMatch(DateTime dt1, DateTime dt2) {
    return dt1.year == dt2.year &&
           dt1.month == dt2.month &&
           dt1.day == dt2.day &&
           dt1.hour == dt2.hour &&
           dt1.minute == dt2.minute;
  }

  // 색상 변경 타이머 시작/관리
  void _startColorTimer() {
    // 이미 타이머가 있으면 취소
    _colorTimer?.cancel(); 
    
    // 1초마다 색상 변경 로직 실행
    _colorTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isMatched) {
        setState(() {
          // 일치할 경우에만 색상 인덱스 변경
          _colorIndex = (_colorIndex + 1) % _backColors.length;
        });
      } else if (_colorIndex != 0) {
        // 불일치하지만 색상이 흰색(0)이 아니면 흰색으로 복귀
        setState(() {
          _colorIndex = 0;
        });
      }
    });
  }

  // 날짜/요일 포맷팅 함수
  String _formatDateTime(DateTime dt, {bool includeSeconds = false}) {
    String datePart = "${dt.year}-${dt.month.toString().padLeft(2, "0")}-${dt.day.toString().padLeft(2, '0')}-${_weekdayToString(dt.weekday)}";
    String timePart = "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, "0")}";
    
    if (includeSeconds) {
      timePart += ":${dt.second.toString().padLeft(2, '0')}";
    }
    
    return "$datePart $timePart";
  }

  // 요일 변환 함수
  String _weekdayToString(int weekday) {
    switch (weekday) {
      case 1: return "월";
      case 2: return "화";
      case 3: return "수";
      case 4: return "목";
      case 5: return "금";
      case 6: return "토";
      case 7: return "일";
      default: return "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 현재 _colorIndex에 따라 배경색 변경
      backgroundColor: _backColors[_colorIndex],
      appBar: AppBar(title: const Text('시간 일치 배경색 변경')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 매 초 갱신되는 현재 시간
            Text(
              '현재 시간 : $currentDateTimeString',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            // 현재 시간과 선택 시간이 일치하면 메시지 표시
            Text(
              _isMatched ? '🎉 시간이 일치합니다! 색상 변경 중! 🎉' : '시간을 일치시켜보세요.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: _isMatched ? Colors.purple : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 300,
              height: 200,
              child: CupertinoDatePicker(
                // 초기에 현재 시간을 표시하도록 설정
                initialDateTime: chosenDateTime ?? DateTime.now(),
                mode: CupertinoDatePickerMode.dateAndTime, // 날짜와 시간 모두 선택 가능
                use24hFormat: true,
                onDateTimeChanged: (value) {
                  chosenDateTime = value;
                  // 선택 시간이 변경될 때마다 일치 여부 확인을 위해 갱신
                  _updateTimeAndCheckMatch(); 
                },
              )
            ),
            const SizedBox(height: 20),
            // 선택된 시간을 포맷팅하여 표시
            Text(
              '선택 시간 : ${chosenDateTime != null ? _formatDateTime(chosenDateTime!) : '시간을 선택하세요!'}',
              style: const TextStyle(fontSize: 16),
            )
          ],
        ),
      ),
    );
  }
}