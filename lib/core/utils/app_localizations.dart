import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'currency': 'LKR.',
      'profile': 'Profile',
      'appinfo': 'App Info',
      'userinfo': 'User Info',
      'name': 'Name',
      'email': 'Email',
      'age': 'Age',
      'gender': 'Gender',
      'address': 'Address',
      'signout': 'Signout',
      //
      'marketingTip1': "Use seasonal trends to boost cucumber sales.",
      'marketingTip2':
          "Engage with local chefs and restaurants for bulk orders.",
      'marketingTip3':
          "Highlight the health benefits of cucumbers in your marketing.",
      'marketingTip4': "Offer recipes and preparation tips alongside sales.",
      'marketingTip5':
          "Utilize social media platforms to reach a broader audience.",
      //
      'currentlanguge': 'Current Language',
      'enterage': 'Add your age',
      'enteremail': 'Add your email',
      'entergender': 'Add your gender',
      'enteraddress': 'Add your address',
      //
      'diseasetitle': 'Disease Analysis',
      'diseasecaptureimage':
          'Capture or choose image of the cucumber using below buttons!',
      'diseasechooseimage': 'Choose a Image',
      'diseasefollowthese': 'Follow these recommendations for better harvest.',
      'DiseaseClass': 'Disease Class:',
      'LeafClass': 'Leaf Class:',
      //
      'leaftitle': 'Leaf Disease Analysis',
      'leafcaptureimage':
          'Capture or choose image of the cucumber leaf using the buttons below!',
      'leafchooseimage': 'Choose a Image',
      'leaffollowthese': 'Follow these recommendations for better harvest.',
      //
      'Weather Condition': 'Weather Condition',
      'bad': 'bad',
      'good': 'good',
      'current': 'Current',
      'condition is :': 'condition is :',
      'soiltitle': 'Soil Indicator',
      'currentsoil': 'Soil Condition is',
      'landRecommended': 'This land is recommended for cucumbers',
      'landNotRecommended': 'This land is not recommended for cucumbers',
      'checkweather': 'Check Weather Forecast using below button',
      'soilfollowthese': 'Follow these recommendations for better crop yield.',
      //
      'dailymarketingtips': 'Your Daily Marketing Tips!',
      'goodRecommendation1':
          'Regularly test soil pH and nutrient levels for optimal growth.',
      'goodRecommendation2':
          'Consider using organic mulches to maintain soil moisture and temperature.',
      'goodRecommendation3':
          'Incorporate compost to improve soil structure and nutrient content.',
      'goodRecommendation4':
          'Practice crop rotation to prevent soil nutrient depletion.',
      'goodRecommendation5':
          'Utilize green manure to enrich the soil naturally.',
      'badRecommendation1':
          'Adjust watering schedules to avoid over or under-watering.',
      'badRecommendation2':
          'Add a liming material to your soil to quickly raise pH.',
      'badRecommendation3':
          'Mix wood ash into the soil to also remove impurities.',
      'badRecommendation4':
          'Incorporate organic matter to improve soil fertility.',
      'badRecommendation5': 'Test for and address any soil compaction issues.',
      //
      'soilphanalysis': 'Soil pH Analysis',
      'recommendeddolomite': 'Recommended Dolomite Dose:',
      'checksoilcondition': 'Check Soil Condition',
      'soilmoisturelevel': 'Moisture Level',
      'soilmoisturelvltitle': 'SOIL MOISTURE LEVEL',
      //
      'welcome': 'Welcome!',
      'enhanceyour': 'Enhance Your Cucumber Farming with AI',
      'cucumbermarket': 'Cucumber Marketing Performance Analysis',
      'landrecommend': 'Land Recommend for Cucumber',
      'cucumberleaf': 'Cucumber Leaf Identification, Diseases Detection',
      'cucumberfruit': 'Cucumber Fruit Identification, Diseases Detection',
      'cucumberpests': 'Cucumber With Pests Analysis',
      'cucumbercultivation': 'Cucumber Cultivation Analysis',
      //
      'marketpricepredictor': 'Market Price Predictor',
      'fruitdiseaseanaly': 'Fruit Disease Analysis',
      'leafdiseaseanaly': 'Leaf Disease Analysis',
      'pestsany': 'Fruit Pests Analysis',
      'soilindica': 'Soil Indicator',
      'landrecomen': 'Land Recomendation',
      //
      'PredictionDetails': 'Prediction Details',
      'HarvestMonths': 'Harvest Months',
      'ExpectedHarvestAmount': 'Expected Harvest Amount (KG)',
      'PredictMarketPrice': 'Predict Market Location',
      'Selectthelocation': 'Select the location',
      'Pleaseselectalocation': 'Land Recomendation',
      'WholesaleMode': 'Wholesale Mode',
      'RetailMode': 'Retail Mode',
      'PredictionResults': 'Prediction Results',
      'Location': 'Location:',
      'HighestIncome': 'Highest Income:',
      'HarvestMonth': 'Harvest Month:',
      'CultivationStart': 'Cultivation Start:',
      'BestNeighbor': 'Best Neighbor:',
      'Comparison': 'Comparison:',
      'NeighborLocationsIncome': 'Neighbor Locations Income',
      'Pleaseenter': 'Please enter',
      // LAND RECOMENDATION
      'LandRecomendation': 'Land Recomendation',
      'SelectForecastDate': 'Select Forecast Date',
      'SelectCustomDate': 'Select Custom Date:',
      'NumberofDays': 'Number of Days:',
      'Pleaseenterthenumber': 'Please enter the number of days',
      'Pleaseselect':
          'Please select a location, date, and enter the number of days.',
      'PredictWeatherForecast': 'Predict Weather Forecast',
      'Failedtoload': 'Failed to load forecast data.',
      'Date': 'Date:',
      'MaxTemp': 'Max Temp',
      'MinTemp': 'Min Temp',
      'RainSum': 'Rain Sum',
      'RainHours': 'Rain Hours',
      'WindSpeedMax': 'Wind Speed Max',
      'OverallConditions': 'AVG Overall Conditions',
      'SelectDate': 'Select Date From Predicted Forecast Dates',
      'AverageRain': 'Average Rain Sum For Next',
      'AverageMax': 'Average Max Temp For Next',
      'CucumberFarming': 'Cucumber Farming Suitability For Next',
      'Days': 'Days:',
      // PESTS ANALYSIS
      'PestsAnalysis': 'Pests Analysis',
      'Capturescanbutton':
          'Capture or choose image of the pests using below buttons!',
      'Followrecommendationspests':
          'Follow these recommendations for destroy pests.',
      'ModelAnalysis': 'Model Analysis Results',
      'Confidence': 'Confidence:',
      'Recommendationsfor': 'Recommendations for',
      'AnalysisResult': 'Analysis Result:',
    },
    'si': {
      'currency': 'රු.',
      'profile': 'පැතිකඩ',
      'appinfo': 'යෙදුම් තොරතුරු',
      'userinfo': 'පරිශීලක තොරතුරු',
      'name': 'නම',
      'email': 'විද්යුත් තැපෑල',
      'age': 'වයස',
      'gender': 'ස්ත්රී පුරුෂ භාවය',
      'address': 'ලිපිනය',
      'signout': 'වරන්න',
      //
      'marketingTip1':
          "පිපිඤ්ඤා අලෙවිය ඉහළ නැංවීමට සෘතුමය ප්‍රවණතා භාවිතා කරන්න.",
      'marketingTip2':
          "තොග ඇණවුම් සඳහා දේශීය සූපවේදීන් සහ අවන්හල් සමඟ සම්බන්ධ වන්න.",
      'marketingTip3':
          "ඔබේ අලෙවිකරණයේදී පිපිඤ්ඤා වල සෞඛ්‍ය ප්‍රතිලාභ ඉස්මතු කරන්න.",
      'marketingTip4': "විකුණුම් සමඟ වට්ටෝරු සහ සූදානම් කිරීමේ ඉඟි පිරිනමන්න.",
      'marketingTip5':
          "පුළුල් ප්‍රේක්ෂක පිරිසක් වෙත ළඟා වීමට සමාජ මාධ්‍ය වේදිකා භාවිතා කරන්න.",
//
      'currentlanguge': 'වත්මන් භාෂාව',
      'enterage': 'වයස ඇතුළත් කරන්න',
      'enteremail': 'විද්‍යුත් තැපෑල ඇතුලත් කරන්න',
      'entergender': 'ස්ත්‍රී පුරුෂ භාවය ඇතුලත් කරන්න',
      'enteraddress': 'ලිපිනය ඇතුලත් කරන්න',
      //
      'diseasetitle': 'රෝග විශ්ලේෂණය',
      'diseasecaptureimage':
          'පහත ස්කෑන් බොත්තම භාවිතයෙන් පිපිඤ්ඤා වල රූපය ග්‍රහණය කර ගන්න හෝ තෝරන්න!',
      'diseasechooseimage': 'රූපයක් තෝරන්න',
      'diseasefollowthese':
          'වඩා හොඳ අස්වැන්නක් සඳහා මෙම නිර්දේශ අනුගමනය කරන්න.',
      'DiseaseClass': 'රෝග පන්තිය:',
      'LeafClass': 'කොළ පන්තිය:',
      //
      'leaftitle': 'රෝග විශ්ලේෂණය',
      'leafcaptureimage':
          'පහත ස්කෑන් බොත්තම භාවිතයෙන් පිපිඤ්ඤා පත්‍රයේ පින්තූරයක් ගන්න හෝ තෝරන්න!',
      'leafchooseimage': 'රූපයක් තෝරන්න',
      'leaffollowthese': 'වඩා හොඳ අස්වැන්නක් සඳහා මෙම නිර්දේශ අනුගමනය කරන්න.',
      //
      
      'Weather Condition': 'කාලගුණ තත්ත්වය',
      'current': 'වත්මන්',
      'bad': 'නරකයි',
      'good': 'හොදයි',
      'condition is :': 'තත්ත්වය වන්නේ:',
      'soiltitle': 'පාංශු දර්ශකය',
      'currentsoil': 'පාංශු තත්ත්වය',
      'landRecommended': 'මෙම ඉඩම පිපිඤ්ඤා සඳහා නිර්දේශ කරනු ලැබේ',
      'landNotRecommended': 'මෙම ඉඩම පිපිඤ්ඤා සඳහා නිර්දේශ නොකරයි',
      'checkweather': 'පහත බොත්තම භාවිතයෙන් කාලගුණ අනාවැකිය පරීක්ෂා කරන්න',
      'soilfollowthese': 'වඩා හොඳ අස්වැන්නක් සඳහා මෙම නිර්දේශ අනුගමනය කරන්න.',
      //
      'dailymarketingtips': 'ඔබේ දෛනික අලෙවිකරණ ඉඟි!',
      'goodRecommendation1':
          'ප්‍රශස්ත වර්ධනය සඳහා පසෙහි pH අගය සහ පෝෂක මට්ටම් නිතිපතා පරීක්ෂා කරන්න.',
      'goodRecommendation2':
          'පසෙහි තෙතමනය හා උෂ්ණත්වය පවත්වා ගැනීම සඳහා කාබනික වසුන් භාවිතා කිරීම සලකා බලන්න.',
      'goodRecommendation3':
          'පස ව්‍යුහය සහ පෝෂක අන්තර්ගතය වැඩි දියුණු කිරීම සඳහා කොම්පෝස්ට් ඇතුළත් කරන්න.',
      'goodRecommendation4':
          'පාංශු පෝෂක ක්ෂය වීම වැළැක්වීම සඳහා බෝග මාරුව පුරුදු කරන්න.',
      'goodRecommendation5':
          'පස ස්වභාවිකව පොහොසත් කිරීම සඳහා හරිත පොහොර භාවිතා කරන්න.',
      'badRecommendation1':
          'අධික ලෙස හෝ අඩුවෙන් ජලය දැමීම වැළැක්වීම සඳහා ජලය දැමීමේ කාලසටහන් සකස් කරන්න.',
      'badRecommendation2':
          'ඉක්මනින් pH අගය ඉහළ නැංවීම සඳහා ඔබේ පසෙහි හුණු ද්රව්ය එකතු කරන්න.',
      'badRecommendation3':
          'අපද්‍රව්‍ය ඉවත් කිරීම සඳහා දැව අළු පසට මිශ්‍ර කරන්න.',
      'badRecommendation4':
          'පාංශු සාරවත් බව වැඩි දියුණු කිරීම සඳහා කාබනික ද්රව්ය ඇතුළත් කරන්න.',
      'badRecommendation5':
          'පාංශු සම්පිණ්ඩන ගැටළු සඳහා පරීක්ෂා කර ඒවාට විසඳුම් ලබා දෙන්න.',
      //
      'soilphanalysis': 'පාංශු pH විශ්ලේෂණය',
      'recommendeddolomite': 'නිර්දේශිත ඩොලමයිට් මාත්‍රාව:',
      'checksoilcondition': 'පාංශු තත්ත්වය පරීක්ෂා කරන්න',
      'landrecomendation': 'පාංශු දර්ශකය',
      'soilmoisturelevel': 'තෙතමන මට්ටම',
      'soilmoisturelvltitle': 'පාංශු තෙතමනය මට්ටම',
      //
      'welcome': 'සාදරයෙන් පිළිගනිමු!',
      'enhanceyour': 'AI සමඟින් ඔබේ පිපිඤ්ඤා වගාව වැඩි දියුණු කරන්න',
      'cucumbermarket': 'පිපිඤ්ඤා අලෙවිකරණ කාර්ය සාධන විශ්ලේෂණය',
      'landrecommend': 'පිපිඤ්ඤා සඳහා ඉඩම් නිර්දේශ කිරීම',
      'cucumberleaf': 'පිපිඤ්ඤා කොළ හඳුනා ගැනීම, රෝග හඳුනා ගැනීම',
      'cucumberfruit': 'පිපිඤ්ඤා ගෙඩි හඳුනාගැනීම, රෝග හඳුනාගැනීම',
      'cucumberpests': 'පළිබෝධ විශ්ලේෂණය සමඟ පිපිඤ්ඤා',
      'cucumbercultivation': 'පිපිඤ්ඤා වගා විශ්ලේෂණය',
      //
      'marketpricepredictor': 'වෙළඳපල මිල අනාවැකිකරු',
      'fruitdiseaseanaly': 'පළතුරු රෝග විශ්ලේෂණය',
      'leafdiseaseanaly': 'පත්ර රෝග විශ්ලේෂණය',
      'pestsany': 'පළතුරු පළිබෝධ විශ්ලේෂණය',
      'soilindica': 'පාංශු දර්ශකය',
      'landrecomen': 'ඉඩම් නිර්දේශය',
      //
      'PredictionDetails': 'අනාවැකි විස්තර',
      'HarvestMonths': 'අස්වැන්න මාස',
      'ExpectedHarvestAmount': 'අපේක්ෂිත අස්වනු ප්‍රමාණය (KG)',
      'PredictMarketPrice': 'වෙළඳපල ස්ථානය පුරෝකථනය කරන්න',
      'Selectthelocation': 'ස්ථානය තෝරන්න',
      'Pleaseselectalocation': 'ඉඩම් නිර්දේශය',
      'WholesaleMode': 'තොග මාදිලිය',
      'RetailMode': 'සිල්ලර මාදිලිය',
      'PredictionResults': 'අනාවැකි ප්රතිඵල',
      'Location': 'ස්ථානය:',
      'HighestIncome': 'ඉහළම ආදායම:',
      'HarvestMonth': 'අස්වැන්න මාසය:',
      'CultivationStart': 'වගා ආරම්භය:',
      'BestNeighbor': 'හොඳම අසල්වැසියා:',
      'Comparison': 'සංසන්දනය:',
      'NeighborLocationsIncome': 'අසල්වැසි ස්ථාන ආදායම',
      'Pleaseenter': 'කරුණාකර ඇතුලත් කරන්න',
      // LAND RECOMENDATION
      'LandRecomendation': 'ඉඩම් නිර්දේශය',
      'SelectForecastDate': 'අනාවැකි දිනය තෝරන්න',
      'SelectCustomDate': 'අභිරුචි දිනය තෝරන්න:',
      'NumberofDays': 'දින ගණන:',
      'Pleaseenterthenumber': 'කරුණාකර දින ගණන ඇතුළත් කරන්න',
      'Pleaseselect': 'කරුණාකර ස්ථානයක්, දිනය තෝරන්න, සහ දින ගණන ඇතුළත් කරන්න.',
      'PredictWeatherForecast': 'කාලගුණ අනාවැකිය පුරෝකථනය කරන්න',
      'Failedtoload': 'පුරෝකථන දත්ත පූරණය කිරීමට අසමත් විය.',
      'Date': 'දිනය:',
      'MaxTemp': 'උපරිම උෂ්ණත්වය',
      'MinTemp': 'අවම උෂ්ණත්වය',
      'RainSum': 'වැසි එකතුව',
      'RainHours': 'වැසි පැය',
      'WindSpeedMax': 'සුළං වේගය උපරිම',
      'OverallConditions': 'සමස්ත කොන්දේසි',
      'SelectDate': 'පුරෝකථනය කළ දින සිට දිනය තෝරන්න',
      'AverageRain': 'මීළඟ සඳහා සාමාන්‍ය වැසි එකතුව',
      'AverageMax': 'ඊළඟ සඳහා සාමාන්‍ය උපරිම උෂ්ණත්වය',
      'CucumberFarming': 'මීලඟට පිපිඤ්ඤා ගොවිතැනට යෝග්‍යයි',
      'Days': 'දින:',
      // PESTS ANALYSIS
      'PestsAnalysis': 'පළිබෝධ විශ්ලේෂණය',
      'Capturescanbutton':
          'පහත ස්කෑන් බොත්තම භාවිතයෙන් පළිබෝධකයන්ගේ රූපය අල්ලා ගන්න හෝ තෝරන්න!',
      'Followrecommendationspests':
          'පළිබෝධකයන් විනාශ කිරීම සඳහා මෙම නිර්දේශ අනුගමනය කරන්න.',
      'ModelAnalysis': 'ආදර්ශ විශ්ලේෂණ ප්රතිඵල',
      'Confidence': 'විශ්වාසය:',
      'Recommendationsfor': 'සඳහා නිර්දේශ',
      'AnalysisResult': 'විශ්ලේෂණ ප්රතිඵල:',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? 'Key not found';
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'si'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
