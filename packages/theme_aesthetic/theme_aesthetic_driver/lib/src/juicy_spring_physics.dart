import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Driver for "Juicy" fluid physics curves and spring simulations (inspired by Harmonoid).
class JuicySpringPhysics {
  static const SpringDescription defaultSpring = SpringDescription(
    mass: 1.0,
    stiffness: 180.0,
    damping: 15.0,
  );

  static const Curve bouncyCurve = ElasticOutCurve(0.8);
}
