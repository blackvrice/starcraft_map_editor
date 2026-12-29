import '../application/documents/isom_fill_controller.dart';
import '../application/terrain/terrain_brush_library.dart';
import '../application/documents/autosave_controller.dart';
import '../application/eud/eud_build_preparation_controller.dart';
import '../application/settings/eud_tool_settings_controller.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../application/commands/editor_command_dispatcher.dart';
import '../application/documents/open_map_controller.dart';
import '../application/documents/save_map_controller.dart';
import '../application/editing/object_editing_controller.dart';
import '../application/editing/object_palette_controller.dart';
import '../application/placement/placement_catalog_controller.dart';
import '../application/eud/eud_build_controller.dart';
import '../application/eud/eud_source_controller.dart';
import '../application/eud/eud_project_workspace.dart';
import '../application/layers/map_layer_controller.dart';
import '../application/operations/operation_progress_controller.dart';
import '../application/ports/settings_store.dart';
import '../application/recent_projects/recent_projects_service.dart';
import '../application/settings/app_language_controller.dart';
import '../application/settings/starcraft_data_asset_settings_controller.dart';
import '../application/terrain/terrain_editing_controller.dart';
import '../presentation/map_canvas/terrain_tile_texture_controller.dart';
import '../presentation/map_canvas/object_sprite_texture_controller.dart';
import '../presentation/localization/l10n.dart';
import '../presentation/shell/editor_shell.dart';
import '../application/documents/document_workspace_controller.dart';
import 'document_workspace_host.dart';

class EditorAppDependencies {
  const EditorAppDependencies({
    required this.commandDispatcher,
    required this.openMapController,
    required this.saveMapController,
    required this.eudBuildController,
    required this.eudSourceController,
    this.eudProjectWorkspace,
    this.eudToolSettingsController,
    this.eudBuildPreparationController,
    required this.operationProgressController,
    required this.recentProjectsService,
    required this.settingsStore,
    required this.starCraftDataAssetSettingsController,
    required this.terrainEditingController,
    required this.mapLayerController,
    required this.objectEditingController,
    required this.objectPaletteController,
    required this.placementCatalogController,
    required this.terrainTileTextureController,
    required this.objectSpriteTextureController,
    this.languageController,
    this.isomFillController,
    this.brushLibrary,
    this.autosaveController,
  });

  final IsomFillController? isomFillController;
  final TerrainBrushLibrary? brushLibrary;
  final AutosaveController? autosaveController;
  final EditorCommandDispatcher commandDispatcher;
  final OpenMapController openMapController;
  final SaveMapController saveMapController;
  final EudBuildController eudBuildController;
  final EudSourceController eudSourceController;
  final EudProjectWorkspace? eudProjectWorkspace;
  final EudToolSettingsController? eudToolSettingsController;
  final EudBuildPreparationController? eudBuildPreparationController;
  final OperationProgressController operationProgressController;
  final RecentProjectsService recentProjectsService;
  final SettingsStore settingsStore;
  final StarCraftDataAssetSettingsController
  starCraftDataAssetSettingsController;
  final TerrainEditingController terrainEditingController;
  final MapLayerController mapLayerController;
  final ObjectEditingController objectEditingController;
  final ObjectPaletteController objectPaletteController;
  final PlacementCatalogController placementCatalogController;
  final TerrainTileTextureController terrainTileTextureController;
  final ObjectSpriteTextureController objectSpriteTextureController;

  /// Display language preference. When omitted the app creates one backed by
  /// [settingsStore].
  final AppLanguageController? languageController;
}

class StarCraftMapEditorApp extends StatefulWidget {
  const StarCraftMapEditorApp({
    required this.dependencies,
    this.workspace,
    super.key,
  });

  final EditorAppDependencies dependencies;
  final DocumentWorkspaceController<EditorAppDependencies>? workspace;

  @override
  State<StarCraftMapEditorApp> createState() => _StarCraftMapEditorAppState();
}

class _StarCraftMapEditorAppState extends State<StarCraftMapEditorApp> {
  late AppLanguageController _languageController;
  late bool _ownsLanguageController;
  StreamSubscription<AppLanguagePreference>? _languageSubscription;

  @override
  void initState() {
    super.initState();
    _attachLanguageController();
  }

  @override
  void didUpdateWidget(StarCraftMapEditorApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dependencies.languageController !=
            widget.dependencies.languageController ||
        oldWidget.dependencies.settingsStore !=
            widget.dependencies.settingsStore) {
      _detachLanguageController();
      _attachLanguageController();
    }
  }

  @override
  void dispose() {
    _detachLanguageController();
    super.dispose();
  }

  void _attachLanguageController() {
    final provided = widget.dependencies.languageController;
    _ownsLanguageController = provided == null;
    _languageController =
        provided ??
        AppLanguageController(store: widget.dependencies.settingsStore);
    _languageSubscription = _languageController.changes.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
    if (_ownsLanguageController) {
      unawaited(_languageController.load());
    }
  }

  void _detachLanguageController() {
    unawaited(_languageSubscription?.cancel());
    _languageSubscription = null;
    if (_ownsLanguageController) {
      _languageController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = widget.dependencies;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3D7EFF),
      brightness: Brightness.dark,
    );

    final highContrast = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3D7EFF),
        brightness: Brightness.dark,
        contrastLevel: 1,
      ).copyWith(surface: Colors.black, onSurface: Colors.white),
      scaffoldBackgroundColor: Colors.black,
      focusColor: const Color(0x6640C4FF),
      useMaterial3: true,
    );
    return MaterialApp(
      highContrastTheme: highContrast,
      highContrastDarkTheme: highContrast,
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: localeForLanguagePreference(_languageController.preference),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        colorScheme: colorScheme,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF11141A),
        useMaterial3: true,
      ),
      home: widget.workspace != null
          ? DocumentWorkspaceHost(
              workspace: widget.workspace!,
              language: _languageController,
            )
          : EditorShell(
              autosaveController: dependencies.autosaveController,
              isomFillController: dependencies.isomFillController,
              brushLibrary: dependencies.brushLibrary,
              commandDispatcher: dependencies.commandDispatcher,
              openMapController: dependencies.openMapController,
              saveMapController: dependencies.saveMapController,
              eudBuildController: dependencies.eudBuildController,
              eudSourceController: dependencies.eudSourceController,
              eudProjectWorkspace: dependencies.eudProjectWorkspace,
              eudToolSettingsController: dependencies.eudToolSettingsController,
              eudBuildPreparationController:
                  dependencies.eudBuildPreparationController,
              operationProgressController:
                  dependencies.operationProgressController,
              recentProjectsService: dependencies.recentProjectsService,
              starCraftDataAssetSettingsController:
                  dependencies.starCraftDataAssetSettingsController,
              terrainEditingController: dependencies.terrainEditingController,
              mapLayerController: dependencies.mapLayerController,
              objectEditingController: dependencies.objectEditingController,
              objectPaletteController: dependencies.objectPaletteController,
              placementCatalogController:
                  dependencies.placementCatalogController,
              terrainTileTextureController:
                  dependencies.terrainTileTextureController,
              objectSpriteTextureController:
                  dependencies.objectSpriteTextureController,
              languageController: _languageController,
            ),
    );
  }
}
