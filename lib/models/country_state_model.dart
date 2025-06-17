class CountryStateResponse {
  final bool success;
  final List<CountryWithStates> data;
  
  CountryStateResponse({
    required this.success,
    required this.data,
  });
  
  factory CountryStateResponse.fromJson(Map<String, dynamic> json) {
    return CountryStateResponse(
      success: json['success'] ?? false,
      data: json['data'] != null
          ? List<CountryWithStates>.from(
              (json['data'] as List).map((x) => CountryWithStates.fromJson(x)))
          : [],
    );
  }
}

class CountryWithStates {
  final int id;
  final String name;
  final String iso3;
  final String iso2;
  final List<StateModel> states;
  
  CountryWithStates({
    required this.id,
    required this.name,
    required this.iso3,
    required this.iso2,
    required this.states,
  });
  
  factory CountryWithStates.fromJson(Map<String, dynamic> json) {
    return CountryWithStates(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      iso3: json['iso3'] ?? '',
      iso2: json['iso2'] ?? '',
      states: json['state'] != null
          ? List<StateModel>.from(
              (json['state'] as List).map((x) => StateModel.fromJson(x)))
          : [],
    );
  }
}

class StateModel {
  final int id;
  final String name;
  final int countryId;
  
  StateModel({
    required this.id,
    required this.name,
    required this.countryId,
  });
  
  factory StateModel.fromJson(Map<String, dynamic> json) {
    return StateModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      countryId: json['country_id'] ?? 0,
    );
  }
}