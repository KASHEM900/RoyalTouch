import 'package:flutter/material.dart';
import 'package:royal_next_app/utils/defines.dart';

Color calculateShade(Color color, int shade) {
  // Ensure shade is within the valid range
  shade = shade.clamp(0, 1000);

  // Calculate the brightness adjustment factor based on the shade
  double adjustment = (shade - 500) / 500;

  // Extract the RGB components of the color
  int red = color.red;
  int green = color.green;
  int blue = color.blue;

  // Adjust the RGB components based on the brightness adjustment
  red = (red + (255 - red) * adjustment).round().clamp(0, 255);
  green = (green + (255 - green) * adjustment).round().clamp(0, 255);
  blue = (blue + (255 - blue) * adjustment).round().clamp(0, 255);

  // Return the adjusted color
  return Color.fromRGBO(red, green, blue, 1.0);
}

Color getColor(int pageIndex) {
  return [
    Colors.teal[200]!,
    Colors.teal[200]!,
    Colors.teal[200]!,
    Colors.teal[200]!,
    Colors.teal[200]!
  ][pageIndex];
}

Gradient getCardBG(int pageIndex) {
  Gradient result = const LinearGradient(
    colors: [
      Colors.black,
      Colors.black,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  switch (pageIndex) {
    case 0:
      {
        result = LinearGradient(
          colors: [
            Colors.teal[500]!.withOpacity(0.7),
            Colors.teal[200]!.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      }
    case 1:
      {
        result = LinearGradient(
          colors: [
            Colors.deepPurple[500]!.withOpacity(0.7),
            Colors.deepPurple[200]!.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      }
    case 2:
      {
        result = LinearGradient(
          colors: [
            Colors.deepOrange[500]!.withOpacity(0.7),
            Colors.deepOrange[200]!.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      }
    case 3:
      {
        result = LinearGradient(
          colors: [
            Colors.lightGreen[500]!.withOpacity(0.7),
            Colors.lightGreen[200]!.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      }
    case 4:
      {
        result = LinearGradient(
          colors: [
            Colors.lightBlue[500]!.withOpacity(0.7),
            Colors.lightBlue[200]!.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        break;
      }
  }

  return result;
}

extension ColorExtension on Color {
  Color darken([int percent = 40]) {
    assert(1 <= percent && percent <= 100);
    final value = 1 - percent / 100;
    return Color.fromARGB(
      alpha,
      (red * value).round(),
      (green * value).round(),
      (blue * value).round(),
    );
  }

  Color lighten([int percent = 40]) {
    assert(1 <= percent && percent <= 100);
    final value = percent / 100;
    return Color.fromARGB(
      alpha,
      (red + ((255 - red) * value)).round(),
      (green + ((255 - green) * value)).round(),
      (blue + ((255 - blue) * value)).round(),
    );
  }

  Color avg(Color other) {
    final red = (this.red + other.red) ~/ 2;
    final green = (this.green + other.green) ~/ 2;
    final blue = (this.blue + other.blue) ~/ 2;
    final alpha = (this.alpha + other.alpha) ~/ 2;
    return Color.fromARGB(alpha, red, green, blue);
  }
}

Widget get_inverted_image(String code) {
  var black_images = {
    'AAPL',
    'UBER',
    'HPQ',
    'SIE',
  };
  if (black_images.contains(code)) {
    return ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          -1, 0, 0, 0, 255, // Red
          0, -1, 0, 0, 255, // Green
          0, 0, -1, 0, 255, // Blue
          0, 0, 0, 1, 0, // Alpha
        ]),
        child: stock_icons_map[code]);
  }
  return stock_icons_map[code]!;
}
