import 'dart:ui';
import 'package:flutter/material.dart';

/// Model untuk mendefinisikan stroke path sebuah huruf/angka.
/// Setiap huruf memiliki daftar [strokes], di mana tiap stroke
/// adalah list [Offset] ternormalisasi dalam coordinate 0.0 – 1.0.
class LetterStroke {
  final String character;
  final List<List<Offset>> strokes;
  late final List<List<Offset>> checkpoints;
  final String displayLabel;

  LetterStroke({
    required this.character,
    required this.strokes,
    required this.displayLabel,
  }) {
    // Checkpoints mencakup seluruh lekukan kurva esensial huruf agar
    // coretan acak/potong kompas tidak dapat memanipulasi validasi.
    checkpoints = strokes.map((stroke) {
      if (stroke.length <= 2) {
        final p0 = stroke.first;
        final p1 = stroke.last;
        return [
          p0,
          Offset(p0.dx + (p1.dx - p0.dx) * 0.33, p0.dy + (p1.dy - p0.dy) * 0.33),
          Offset(p0.dx + (p1.dx - p0.dx) * 0.66, p0.dy + (p1.dy - p0.dy) * 0.66),
          p1,
        ];
      }
      return List<Offset>.from(stroke);
    }).toList();
  }
}

class MenulisData {
  MenulisData._();

  // ─── Angka 0-9 ────────────────────────────────────────────
  // Koordinat ternormalisasi [0,1] dipetakan ke letter box 1:1 (y: 0.10..0.90)
  static final List<LetterStroke> angka = [
    LetterStroke(
      character: '0',
      displayLabel: '0',
      strokes: [
        [
          Offset(0.50, 0.10),
          Offset(0.65, 0.13),
          Offset(0.73, 0.25),
          Offset(0.76, 0.40),
          Offset(0.76, 0.60),
          Offset(0.73, 0.75),
          Offset(0.65, 0.87),
          Offset(0.50, 0.90),
          Offset(0.35, 0.87),
          Offset(0.27, 0.75),
          Offset(0.24, 0.60),
          Offset(0.24, 0.40),
          Offset(0.27, 0.25),
          Offset(0.35, 0.13),
          Offset(0.50, 0.10),
        ],
      ],
    ),
    LetterStroke(
      character: '1',
      displayLabel: '1',
      strokes: [
        [Offset(0.38, 0.23), Offset(0.54, 0.10), Offset(0.54, 0.90)],
      ],
    ),
    LetterStroke(
      character: '2',
      displayLabel: '2',
      strokes: [
        [
          Offset(0.26, 0.28),
          Offset(0.34, 0.14),
          Offset(0.50, 0.10),
          Offset(0.67, 0.15),
          Offset(0.74, 0.29),
          Offset(0.68, 0.46),
          Offset(0.48, 0.65),
          Offset(0.24, 0.90),
          Offset(0.76, 0.90),
        ],
      ],
    ),
    LetterStroke(
      character: '3',
      displayLabel: '3',
      strokes: [
        [
          Offset(0.27, 0.22),
          Offset(0.38, 0.11),
          Offset(0.55, 0.10),
          Offset(0.70, 0.19),
          Offset(0.72, 0.34),
          Offset(0.60, 0.46),
          Offset(0.43, 0.49),
        ],
        [
          Offset(0.43, 0.49),
          Offset(0.64, 0.52),
          Offset(0.75, 0.65),
          Offset(0.72, 0.82),
          Offset(0.55, 0.90),
          Offset(0.36, 0.88),
          Offset(0.25, 0.78),
        ],
      ],
    ),
    LetterStroke(
      character: '4',
      displayLabel: '4',
      strokes: [
        [Offset(0.62, 0.10), Offset(0.22, 0.64), Offset(0.79, 0.64)],
        [Offset(0.62, 0.10), Offset(0.62, 0.90)],
      ],
    ),
    LetterStroke(
      character: '5',
      displayLabel: '5',
      strokes: [
        [
          Offset(0.72, 0.10),
          Offset(0.28, 0.10),
          Offset(0.28, 0.45),
          Offset(0.48, 0.39),
          Offset(0.67, 0.46),
          Offset(0.76, 0.62),
          Offset(0.70, 0.81),
          Offset(0.50, 0.90),
          Offset(0.28, 0.82),
        ],
      ],
    ),
    LetterStroke(
      character: '6',
      displayLabel: '6',
      strokes: [
        [
          Offset(0.66, 0.14),
          Offset(0.48, 0.10),
          Offset(0.31, 0.24),
          Offset(0.24, 0.50),
          Offset(0.25, 0.74),
          Offset(0.38, 0.88),
          Offset(0.56, 0.90),
          Offset(0.72, 0.80),
          Offset(0.76, 0.64),
          Offset(0.67, 0.49),
          Offset(0.49, 0.45),
          Offset(0.32, 0.51),
          Offset(0.24, 0.62),
        ],
      ],
    ),
    LetterStroke(
      character: '7',
      displayLabel: '7',
      strokes: [
        [Offset(0.24, 0.10), Offset(0.76, 0.10), Offset(0.38, 0.90)],
      ],
    ),
    LetterStroke(
      character: '8',
      displayLabel: '8',
      strokes: [
        [
          Offset(0.50, 0.48),
          Offset(0.67, 0.39),
          Offset(0.71, 0.24),
          Offset(0.61, 0.12),
          Offset(0.50, 0.10),
          Offset(0.38, 0.12),
          Offset(0.29, 0.24),
          Offset(0.32, 0.39),
          Offset(0.50, 0.48),
          Offset(0.71, 0.58),
          Offset(0.75, 0.73),
          Offset(0.65, 0.87),
          Offset(0.50, 0.90),
          Offset(0.34, 0.87),
          Offset(0.25, 0.73),
          Offset(0.29, 0.58),
          Offset(0.50, 0.48),
        ],
      ],
    ),
    LetterStroke(
      character: '9',
      displayLabel: '9',
      strokes: [
        [
          Offset(0.72, 0.32),
          Offset(0.64, 0.14),
          Offset(0.48, 0.10),
          Offset(0.31, 0.16),
          Offset(0.25, 0.33),
          Offset(0.31, 0.49),
          Offset(0.48, 0.54),
          Offset(0.65, 0.48),
          Offset(0.72, 0.32),
        ],
        [
          Offset(0.72, 0.28),
          Offset(0.72, 0.64),
          Offset(0.67, 0.82),
          Offset(0.50, 0.90),
          Offset(0.33, 0.86),
        ],
      ],
    ),
  ];

  // ─── Huruf A-Z ─────────────────────────────────────────────
  static final List<LetterStroke> huruf = [
    LetterStroke(
      character: 'A',
      displayLabel: 'A',
      strokes: [
        [Offset(0.50, 0.10), Offset(0.18, 0.90)],
        [Offset(0.50, 0.10), Offset(0.82, 0.90)],
        [Offset(0.29, 0.62), Offset(0.71, 0.62)],
      ],
    ),
    LetterStroke(
      character: 'B',
      displayLabel: 'B',
      strokes: [
        [Offset(0.28, 0.10), Offset(0.28, 0.90)],
        [
          Offset(0.28, 0.10),
          Offset(0.55, 0.10),
          Offset(0.68, 0.18),
          Offset(0.71, 0.29),
          Offset(0.68, 0.41),
          Offset(0.55, 0.48),
          Offset(0.28, 0.48),
        ],
        [
          Offset(0.28, 0.48),
          Offset(0.58, 0.48),
          Offset(0.73, 0.57),
          Offset(0.76, 0.69),
          Offset(0.73, 0.82),
          Offset(0.58, 0.90),
          Offset(0.28, 0.90),
        ],
      ],
    ),
    LetterStroke(
      character: 'C',
      displayLabel: 'C',
      strokes: [
        [
          Offset(0.77, 0.25),
          Offset(0.66, 0.13),
          Offset(0.50, 0.10),
          Offset(0.33, 0.15),
          Offset(0.23, 0.32),
          Offset(0.21, 0.50),
          Offset(0.23, 0.68),
          Offset(0.33, 0.85),
          Offset(0.50, 0.90),
          Offset(0.66, 0.87),
          Offset(0.77, 0.75),
        ],
      ],
    ),
    LetterStroke(
      character: 'D',
      displayLabel: 'D',
      strokes: [
        [Offset(0.26, 0.10), Offset(0.26, 0.90)],
        [
          Offset(0.26, 0.10),
          Offset(0.50, 0.10),
          Offset(0.68, 0.16),
          Offset(0.77, 0.32),
          Offset(0.79, 0.50),
          Offset(0.77, 0.68),
          Offset(0.68, 0.84),
          Offset(0.50, 0.90),
          Offset(0.26, 0.90),
        ],
      ],
    ),
    LetterStroke(
      character: 'E',
      displayLabel: 'E',
      strokes: [
        [Offset(0.30, 0.10), Offset(0.30, 0.90)],
        [Offset(0.30, 0.10), Offset(0.72, 0.10)],
        [Offset(0.30, 0.50), Offset(0.64, 0.50)],
        [Offset(0.30, 0.90), Offset(0.72, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'F',
      displayLabel: 'F',
      strokes: [
        [Offset(0.30, 0.10), Offset(0.30, 0.90)],
        [Offset(0.30, 0.10), Offset(0.72, 0.10)],
        [Offset(0.30, 0.50), Offset(0.64, 0.50)],
      ],
    ),
    LetterStroke(
      character: 'G',
      displayLabel: 'G',
      strokes: [
        [
          Offset(0.76, 0.25),
          Offset(0.65, 0.13),
          Offset(0.49, 0.10),
          Offset(0.31, 0.17),
          Offset(0.22, 0.38),
          Offset(0.23, 0.63),
          Offset(0.35, 0.84),
          Offset(0.54, 0.90),
          Offset(0.76, 0.76),
          Offset(0.78, 0.52),
          Offset(0.52, 0.52),
        ],
      ],
    ),
    LetterStroke(
      character: 'H',
      displayLabel: 'H',
      strokes: [
        [Offset(0.26, 0.10), Offset(0.26, 0.90)],
        [Offset(0.74, 0.10), Offset(0.74, 0.90)],
        [Offset(0.26, 0.50), Offset(0.74, 0.50)],
      ],
    ),
    LetterStroke(
      character: 'I',
      displayLabel: 'I',
      strokes: [
        [Offset(0.50, 0.10), Offset(0.50, 0.90)],
        [Offset(0.32, 0.10), Offset(0.68, 0.10)],
        [Offset(0.32, 0.90), Offset(0.68, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'J',
      displayLabel: 'J',
      strokes: [
        [Offset(0.34, 0.10), Offset(0.74, 0.10)],
        [
          Offset(0.58, 0.10),
          Offset(0.58, 0.66),
          Offset(0.53, 0.82),
          Offset(0.41, 0.90),
          Offset(0.28, 0.86),
          Offset(0.22, 0.74),
        ],
      ],
    ),
    LetterStroke(
      character: 'K',
      displayLabel: 'K',
      strokes: [
        [Offset(0.28, 0.10), Offset(0.28, 0.90)],
        [Offset(0.74, 0.10), Offset(0.28, 0.52)],
        [Offset(0.28, 0.52), Offset(0.74, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'L',
      displayLabel: 'L',
      strokes: [
        [Offset(0.30, 0.10), Offset(0.30, 0.90)],
        [Offset(0.30, 0.90), Offset(0.72, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'M',
      displayLabel: 'M',
      strokes: [
        [Offset(0.20, 0.10), Offset(0.20, 0.90)],
        [Offset(0.20, 0.10), Offset(0.50, 0.60)],
        [Offset(0.50, 0.60), Offset(0.80, 0.10)],
        [Offset(0.80, 0.10), Offset(0.80, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'N',
      displayLabel: 'N',
      strokes: [
        [Offset(0.26, 0.10), Offset(0.26, 0.90)],
        [Offset(0.26, 0.10), Offset(0.74, 0.90)],
        [Offset(0.74, 0.10), Offset(0.74, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'O',
      displayLabel: 'O',
      strokes: [
        [
          Offset(0.50, 0.10),
          Offset(0.65, 0.13),
          Offset(0.75, 0.24),
          Offset(0.79, 0.40),
          Offset(0.79, 0.60),
          Offset(0.75, 0.76),
          Offset(0.65, 0.87),
          Offset(0.50, 0.90),
          Offset(0.35, 0.87),
          Offset(0.25, 0.76),
          Offset(0.21, 0.60),
          Offset(0.21, 0.40),
          Offset(0.25, 0.24),
          Offset(0.35, 0.13),
          Offset(0.50, 0.10),
        ],
      ],
    ),
    LetterStroke(
      character: 'P',
      displayLabel: 'P',
      strokes: [
        [Offset(0.28, 0.10), Offset(0.28, 0.90)],
        [
          Offset(0.28, 0.10),
          Offset(0.56, 0.10),
          Offset(0.70, 0.18),
          Offset(0.74, 0.31),
          Offset(0.70, 0.44),
          Offset(0.56, 0.52),
          Offset(0.28, 0.52),
        ],
      ],
    ),
    LetterStroke(
      character: 'Q',
      displayLabel: 'Q',
      strokes: [
        [
          Offset(0.50, 0.10),
          Offset(0.65, 0.13),
          Offset(0.75, 0.24),
          Offset(0.79, 0.40),
          Offset(0.79, 0.60),
          Offset(0.75, 0.76),
          Offset(0.65, 0.87),
          Offset(0.50, 0.90),
          Offset(0.35, 0.87),
          Offset(0.25, 0.76),
          Offset(0.21, 0.60),
          Offset(0.21, 0.40),
          Offset(0.25, 0.24),
          Offset(0.35, 0.13),
          Offset(0.50, 0.10),
        ],
        [Offset(0.56, 0.66), Offset(0.80, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'R',
      displayLabel: 'R',
      strokes: [
        [Offset(0.28, 0.10), Offset(0.28, 0.90)],
        [
          Offset(0.28, 0.10),
          Offset(0.56, 0.10),
          Offset(0.70, 0.18),
          Offset(0.74, 0.31),
          Offset(0.70, 0.44),
          Offset(0.56, 0.52),
          Offset(0.28, 0.52),
        ],
        [Offset(0.46, 0.52), Offset(0.75, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'S',
      displayLabel: 'S',
      strokes: [
        [
          Offset(0.72, 0.21),
          Offset(0.61, 0.11),
          Offset(0.46, 0.10),
          Offset(0.32, 0.16),
          Offset(0.26, 0.28),
          Offset(0.32, 0.41),
          Offset(0.50, 0.49),
          Offset(0.68, 0.57),
          Offset(0.75, 0.70),
          Offset(0.69, 0.83),
          Offset(0.53, 0.90),
          Offset(0.36, 0.88),
          Offset(0.25, 0.77),
        ],
      ],
    ),
    LetterStroke(
      character: 'T',
      displayLabel: 'T',
      strokes: [
        [Offset(0.22, 0.10), Offset(0.78, 0.10)],
        [Offset(0.50, 0.10), Offset(0.50, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'U',
      displayLabel: 'U',
      strokes: [
        [
          Offset(0.26, 0.10),
          Offset(0.26, 0.62),
          Offset(0.31, 0.79),
          Offset(0.41, 0.88),
          Offset(0.50, 0.90),
          Offset(0.59, 0.88),
          Offset(0.69, 0.79),
          Offset(0.74, 0.62),
          Offset(0.74, 0.10),
        ],
      ],
    ),
    LetterStroke(
      character: 'V',
      displayLabel: 'V',
      strokes: [
        [Offset(0.22, 0.10), Offset(0.50, 0.90)],
        [Offset(0.50, 0.90), Offset(0.78, 0.10)],
      ],
    ),
    LetterStroke(
      character: 'W',
      displayLabel: 'W',
      strokes: [
        [Offset(0.16, 0.10), Offset(0.32, 0.90)],
        [Offset(0.32, 0.90), Offset(0.50, 0.32)],
        [Offset(0.50, 0.32), Offset(0.68, 0.90)],
        [Offset(0.68, 0.90), Offset(0.84, 0.10)],
      ],
    ),
    LetterStroke(
      character: 'X',
      displayLabel: 'X',
      strokes: [
        [Offset(0.22, 0.10), Offset(0.78, 0.90)],
        [Offset(0.78, 0.10), Offset(0.22, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'Y',
      displayLabel: 'Y',
      strokes: [
        [Offset(0.22, 0.10), Offset(0.50, 0.52)],
        [Offset(0.78, 0.10), Offset(0.50, 0.52)],
        [Offset(0.50, 0.52), Offset(0.50, 0.90)],
      ],
    ),
    LetterStroke(
      character: 'Z',
      displayLabel: 'Z',
      strokes: [
        [Offset(0.22, 0.10), Offset(0.78, 0.10)],
        [Offset(0.78, 0.10), Offset(0.22, 0.90)],
        [Offset(0.22, 0.90), Offset(0.78, 0.90)],
      ],
    ),
  ];

  static List<LetterStroke> get allItems => [...angka, ...huruf];
}
