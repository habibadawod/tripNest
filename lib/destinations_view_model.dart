import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'data/db_helper.dart';
import 'models/destination.dart';

// Lab 4 Task 5 - MVVM: the loading logic leaves the screen.
// (Lab 4 also kept favoriteNames + SharedPreferencesAsync here;
//  Lab 8 moved favorites into FavoritesCubit.)
class DestinationsViewModel extends ChangeNotifier {
  List<Destination> destinations = [];
  bool isLoading = true;
  String? error;

  void load() {
    loadCachedDestinations(); // Lab 4 Task 4.5 - cache first
    fetchDestinations(); // then the network
  }

  // Lab 4 Task 4.5
  Future<void> loadCachedDestinations() async {
    final cached = await DBHelper.getCachedDestinations();
    if (destinations.isEmpty) {
      destinations = cached;
      notifyListeners();
    }
  }

  // Lab 3 Task 7 - fetch with Dio
  Future<void> fetchDestinations() async {
    try {
      final response = await Dio().get(
          'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code');
      final List data = response.data;
      destinations = data
          .map((e) => Destination.fromJson(e as Map<String, dynamic>))
          .toList();
      DBHelper.cacheDestinations(destinations); // Lab 4 Task 4.5 - refresh cache
    } catch (e) {
      print(e);
      error = 'Could not load destinations';
    }
    isLoading = false;
    notifyListeners();
  }
}
