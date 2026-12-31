import 'package:flutter/widgets.dart' show BuildContext, Page;
import 'package:material_ui/material_ui.dart' show MaterialPage;
import 'package:octopus/octopus.dart';

/// Builds the pages of the router with `material_ui`, whose theme the application uses.
/// The default builder of octopus uses package:flutter/material: it does not see that theme, so page transitions
/// paint the light default background. Remove once octopus migrates to material_ui.
Page<Object?> buildRouterPage(BuildContext context, OctopusRoute route, OctopusState state, OctopusNode node) =>
    MaterialPage<Object?>(
      key: route.createKey(node),
      name: node.name,
      arguments: node.arguments,
      child: InheritedOctopusRoute(node: node, child: route.builder(context, state, node)),
    );
