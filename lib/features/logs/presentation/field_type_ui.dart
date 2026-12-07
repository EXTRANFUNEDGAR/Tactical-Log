import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';

String fieldTypeLabel(FieldType t) => switch (t) {
      FieldType.text => 'Texto',
      FieldType.number => 'Número / medida',
      FieldType.select => 'Selector',
      FieldType.checkbox => 'Casilla',
      FieldType.datetime => 'Fecha y hora',
      FieldType.gps => 'Coordenadas GPS',
    };

IconData fieldTypeIcon(FieldType t) => switch (t) {
      FieldType.text => Icons.notes,
      FieldType.number => Icons.straighten,
      FieldType.select => Icons.arrow_drop_down_circle_outlined,
      FieldType.checkbox => Icons.check_box_outlined,
      FieldType.datetime => Icons.schedule,
      FieldType.gps => Icons.my_location,
    };

FieldType fieldTypeFrom(String name) =>
    FieldType.values.asNameMap()[name] ?? FieldType.text;