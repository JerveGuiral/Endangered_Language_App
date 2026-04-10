import 'package:flutter/material.dart';

class Language {
  final String id;
  final String name;
  final String region;
  final String languageFamily;
  final int speakersEstimate;
  final IconData icon;
  final String description;
  final List<String> dialects;

  Language({
    required this.id,
    required this.name,
    required this.region,
    required this.languageFamily,
    required this.speakersEstimate,
    required this.icon,
    required this.description,
    required this.dialects,
  });
}

// List of endangered languages from Mindanao
final List<Language> languages = [
  Language(
    id: 'blaan',
    name: 'Blaan',
    region: 'South Cotabato, Sarangani',
    languageFamily: 'Austronesian',
    speakersEstimate: 75000,
    icon: Icons.terrain,
    description: 'An Austronesian language spoken by the Blaan people in the southern Philippines.',
    dialects: ['Koronadal Blaan', 'Sarangani Blaan'],
  ),
  Language(
    id: 'higaonon',
    name: 'Higaonon',
    region: 'Bukidnon, Misamis Oriental',
    languageFamily: 'Austronesian',
    speakersEstimate: 60000,
    icon: Icons.forest,
    description: 'A Manobo language spoken by the Higaonon people in northern Mindanao.',
    dialects: ['Western Higaonon', 'Eastern Higaonon'],
  ),
  Language(
    id: 'butuanon',
    name: 'Butuanon',
    region: 'Agusan del Norte, Surigao',
    languageFamily: 'Austronesian',
    speakersEstimate: 35000,
    icon: Icons.waves,
    description: 'A Visayan language spoken in the northeastern part of Mindanao.',
    dialects: ['Butuanon Proper', 'Surigao Butuanon'],
  ),
  Language(
    id: 'manobo',
    name: 'Manobo',
    region: 'Various parts of Mindanao',
    languageFamily: 'Austronesian',
    speakersEstimate: 250000,
    icon: Icons.agriculture,
    description: 'A group of related languages spoken by various Manobo tribes.',
    dialects: ['Agusan Manobo', 'Davao Manobo', 'Cotabato Manobo'],
  ),
  Language(
    id: 'tboli',
    name: 'T\'boli',
    region: 'South Cotabato, Sultan Kudarat',
    languageFamily: 'Austronesian',
    speakersEstimate: 100000,
    icon: Icons.music_note,
    description: 'An Austronesian language known for its rich oral literature.',
    dialects: ['Lake Sebu T\'boli', 'Tampakan T\'boli'],
  ),
  Language(
    id: 'mandaya',
    name: 'Mandaya',
    region: 'Davao Oriental, Davao de Oro',
    languageFamily: 'Austronesian',
    speakersEstimate: 50000,
    icon: Icons.art_track,
    description: 'An Austronesian language spoken by the Mandaya people.',
    dialects: ['Davao Oriental Mandaya', 'Davao de Oro Mandaya'],
  ),
  Language(
    id: 'mamanwa',
    name: 'Mamanwa',
    region: 'Surigao, Agusan',
    languageFamily: 'Austronesian',
    speakersEstimate: 5000,
    icon: Icons.nature_people,
    description: 'A critically endangered language spoken by the Mamanwa indigenous people.',
    dialects: ['Surigao Mamanwa', 'Agusan Mamanwa'],
  ),
  Language(
    id: 'kalagan',
    name: 'Kalagan',
    region: 'Davao Region',
    languageFamily: 'Austronesian',
    speakersEstimate: 40000,
    icon: Icons.grain,
    description: 'An Austronesian language spoken in the Davao region.',
    dialects: ['Davao Kalagan', 'Digos Kalagan'],
  ),
];
