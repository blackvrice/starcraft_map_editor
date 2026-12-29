import 'dart:developer' as developer;
import 'dart:math' as math;
import 'dart:typed_data' show Float32List;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../application/layers/map_layer_controller.dart';
import '../../application/layers/selection_navigation_controller.dart';
import '../../application/placement/placement_catalog_controller.dart';
import '../../application/ports/starcraft_object_atlas_gateway.dart';
import '../../application/terrain/terrain_editing_controller.dart';
import '../../domain/terrain/terrain_tile_display_value.dart';
import '../../domain/terrain/terrain_analysis_view.dart';
import '../../domain/placement/unit_range_projection.dart';
import '../../domain/placement/unit_power_catalog.dart';
import '../../domain/placement/unit_psi_field.dart';
import '../localization/l10n.dart';
import 'object_sprite_texture.dart';
import 'object_sprite_texture_controller.dart';
import 'terrain_tile_texture.dart';
import 'terrain_tile_texture_controller.dart';

typedef MapCanvasPaintObserver = void Function(MapCanvasPaintMetrics metrics);

final class MapCanvasPaintMetrics {
  const MapCanvasPaintMetrics({
    required this.paintDuration,
    required this.mapWidth,
    required this.mapHeight,
    required this.zoom,
    required this.gridStep,
    required this.visibleTiles,
    required this.textureTileCount,
    required this.fallbackTileCount,
    this.fallbackDrawCount = 0,
    required this.unsupportedTileCount,
    required this.objectTextureCount,
    required this.objectMarkerCount,
    required this.culledObjectCount,
    this.analysisTileCount = 0,
    this.analysisMiniTileCount = 0,
  });

  final Duration paintDuration;
  final int mapWidth;
  final int mapHeight;
  final double zoom;
  final int gridStep;
  final MapCanvasVisibleTiles visibleTiles;
  final int textureTileCount;
  final int fallbackTileCount;
  final int fallbackDrawCount;
  final int unsupportedTileCount;
  final int objectTextureCount;
  final int objectMarkerCount;
  final int culledObjectCount;
  final int analysisTileCount, analysisMiniTileCount;

  int get paintedTerrainTileCount =>
      textureTileCount + fallbackTileCount + unsupportedTileCount;

  int get paintedObjectCount => objectTextureCount + objectMarkerCount;

  int get visitedObjectCount => paintedObjectCount + culledObjectCount;
}

final class MapCanvasFocusNode extends FocusNode {
  MapCanvasFocusNode() : super(debugLabel: 'Map canvas');
}

class MapCanvas extends StatefulWidget {
  const MapCanvas({
    required this.mapWidth,
    required this.mapHeight,
    this.rawTileValues,
    this.analysisView,
    this.analysisMode = TerrainAnalysisMode.off,
    this.distanceMeasurement,
    this.rangeProjection,
    this.powerField,
    this.showLayoutPower = false,
    this.terrainTextureState = const TerrainTileTextureState.idle(),
    this.objectSpriteTextureState = const ObjectSpriteTextureState.idle(),
    this.editingTool = TerrainEditingTool.select,
    this.selectedTile,
    this.onTileSelected,
    this.onEditingToolRequested,
    this.onCanvasSelected,
    this.onSelectionRequested,
    this.onOverlapSelectionRequested,
    this.onSelectionCleared,
    this.navigationTarget,
    this.interactionRevision = 0,
    this.onSelectionRegionRequested,
    this.onSelectedObjectsMoved,
    this.layerScene,
    this.onBrushStrokeStarted,
    this.onBrushStroke,
    this.onBrushStrokeEnded,
    this.onBrushStrokeCancelled,
    this.onRectangleFilled,
    this.onPaintMeasured,
    this.fogValues,
    this.fogPlayer,
    this.isObjectPlacementActive = false,
    this.placementGhost,
    this.gridVisible = true,
    this.gridSpacingPixels,
    this.contentPadding = 24,
    this.maximumTileExtent = 32,
    super.key,
  }) : assert(mapWidth > 0),
       assert(mapHeight > 0),
       assert(contentPadding >= 0),
       assert(maximumTileExtent > 0);

  final int mapWidth;
  final int mapHeight;
  final List<int>? rawTileValues;
  final TerrainAnalysisView? analysisView;
  final TerrainAnalysisMode analysisMode;
  final MapDistanceMeasurement? distanceMeasurement;
  final UnitRangeProjection? rangeProjection;
  final UnitPowerField? powerField;
  final bool showLayoutPower;
  final List<int>? fogValues;
  final int? fogPlayer;
  final TerrainTileTextureState terrainTextureState;
  final ObjectSpriteTextureState objectSpriteTextureState;
  final TerrainEditingTool editingTool;
  final TerrainTileCoordinate? selectedTile;
  final ValueChanged<TerrainTileCoordinate>? onTileSelected;
  final ValueChanged<TerrainEditingTool>? onEditingToolRequested;
  final ValueChanged<MapCanvasPointerCoordinate>? onCanvasSelected;
  final ValueChanged<MapCanvasSelectionRequest>? onSelectionRequested;
  final ValueChanged<MapCanvasOverlapRequest>? onOverlapSelectionRequested;
  final VoidCallback? onSelectionCleared;
  final MapNavigationTarget? navigationTarget;
  final int interactionRevision;
  final ValueChanged<MapCanvasSelectionRegionRequest>?
  onSelectionRegionRequested;
  final ValueChanged<MapCanvasMoveRequest>? onSelectedObjectsMoved;
  final MapLayerScene? layerScene;
  final VoidCallback? onBrushStrokeStarted;
  final ValueChanged<List<TerrainTileCoordinate>>? onBrushStroke;
  final VoidCallback? onBrushStrokeEnded;
  final VoidCallback? onBrushStrokeCancelled;
  final ValueChanged<TerrainTileRegion>? onRectangleFilled;
  final MapCanvasPaintObserver? onPaintMeasured;
  final bool isObjectPlacementActive;
  final MapCanvasPlacementGhost? placementGhost;
  final bool gridVisible;
  final int? gridSpacingPixels;
  final double contentPadding;
  final double maximumTileExtent;

  @override
  State<MapCanvas> createState() => _MapCanvasState();
}

class _MapCanvasState extends State<MapCanvas> {
  static const _minimumZoom = 0.25;
  static const _maximumZoom = 32.0;
  static const _zoomStep = 1.25;

  final _focusNode = MapCanvasFocusNode();
  TerrainTileCoordinate? _keyboardTile;

  double _zoom = 1;
  Offset _requestedPan = Offset.zero;
  Offset? _pointerPosition;
  int? _activePanPointer;
  Offset? _dragStartPosition;
  Offset? _dragStartPan;
  int? _activeEditPointer;
  TerrainTileCoordinate? _lastBrushTile;
  TerrainTileCoordinate? _rectangleStart;
  TerrainTileCoordinate? _rectangleEnd;
  MapCanvasPointerCoordinate? _selectionStart;
  CatalogPlacementPreview? _renderedPlacement, _pressedPlacement;
  MapCanvasPointerCoordinate? _selectionEnd;
  Offset? _selectionStartPosition;
  bool _selectionAdditive = false;
  bool _selectionCycle = false;
  bool _selectionMovesObjects = false;
  bool _selectionDragged = false;
  List<int>? _summarizedRawTileValues;
  List<int>? _summarizedUnsupportedRawValues;
  TerrainTileDisplaySummary? _terrainDisplaySummary;
  MapNavigationTarget? _appliedNavigation;

  @override
  void didUpdateWidget(MapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mapWidth != widget.mapWidth ||
        oldWidget.mapHeight != widget.mapHeight) {
      _resetCamera(notify: false);
    } else if (oldWidget.editingTool != widget.editingTool ||
        oldWidget.interactionRevision != widget.interactionRevision) {
      _cancelEditGesture(notify: false);
      _activePanPointer = null;
    }
    if (widget.isObjectPlacementActive) _keyboardTile = null;
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const Key('map-canvas'),
      color: MapCanvasPainter.viewportBackground,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!constraints.hasBoundedWidth ||
              !constraints.hasBoundedHeight ||
              constraints.maxWidth <= 0 ||
              constraints.maxHeight <= 0) {
            return const SizedBox.shrink();
          }

          final viewportSize = Size(
            constraints.maxWidth,
            constraints.maxHeight,
          );
          final target = widget.navigationTarget;
          if (target != null && !identical(target, _appliedNavigation)) {
            _appliedNavigation = target;
            _navigateBounds(
              viewportSize,
              target.left,
              target.top,
              target.right,
              target.bottom,
              fit: target.fit,
            );
          }
          final layout = MapCanvasLayout.view(
            viewportSize: viewportSize,
            mapWidth: widget.mapWidth,
            mapHeight: widget.mapHeight,
            zoom: _zoom,
            panOffset: _requestedPan,
            contentPadding: widget.contentPadding,
            maximumTileExtent: widget.maximumTileExtent,
          );
          final expectedTileCount = widget.mapWidth * widget.mapHeight;
          final terrainValues =
              widget.rawTileValues != null &&
                  widget.rawTileValues!.length == expectedTileCount
              ? widget.rawTileValues
              : null;
          final terrainDisplaySummary = _displaySummaryFor(
            terrainValues,
            widget.terrainTextureState.unsupportedRawValues,
          );
          final renderMode = _renderModeFor(
            terrainValues: terrainValues,
            terrainDisplaySummary: terrainDisplaySummary,
          );
          final coordinate = _pointerPosition == null
              ? null
              : layout.coordinateAt(_pointerPosition!);
          final ghost = widget.placementGhost;
          _renderedPlacement = coordinate == null
              ? null
              : ghost?.inspectPlacement?.call(
                  coordinate.pixelX,
                  coordinate.pixelY,
                );
          final ghostPoint = coordinate == null
              ? null
              : ghost?.pointAt?.call(coordinate.pixelX, coordinate.pixelY);
          final placementIssue = ghost == null || coordinate == null
              ? null
              : _renderedPlacement != null
              ? _renderedPlacement!.issueCode
              : ghost.issueCodeAtPixel != null
              ? ghost.issueCodeAtPixel!(coordinate.pixelX, coordinate.pixelY)
              : ghost.issueCodeAt?.call(
                  ghost.originX(coordinate.tileX),
                  ghost.originY(coordinate.tileY),
                );
          final rectanglePreview =
              _rectangleStart == null || _rectangleEnd == null
              ? null
              : TerrainTileRegion.fromCorners(_rectangleStart!, _rectangleEnd!);
          final selectionRegionPreview =
              _selectionStart == null ||
                  _selectionEnd == null ||
                  _selectionMovesObjects ||
                  !_selectionDragged
              ? null
              : MapLayerPixelRegion.fromCorners(
                  firstX: _selectionStart!.pixelX,
                  firstY: _selectionStart!.pixelY,
                  secondX: _selectionEnd!.pixelX,
                  secondY: _selectionEnd!.pixelY,
                );
          final selectionMovePreview =
              _selectionStart == null ||
                  _selectionEnd == null ||
                  !_selectionMovesObjects ||
                  !_selectionDragged
              ? null
              : MapCanvasMoveRequest(
                  dx: _selectionEnd!.pixelX - _selectionStart!.pixelX,
                  dy: _selectionEnd!.pixelY - _selectionStart!.pixelY,
                );

          return Focus(
            focusNode: _focusNode,
            onFocusChange: (focused) => setState(() {
              if (!focused) _keyboardTile = null;
            }),
            onKeyEvent: (node, event) => _handleKeyEvent(node, event, layout),
            child: MouseRegion(
              cursor: _cursor,
              onHover: (event) => _updatePointerPosition(event.localPosition),
              onExit: (_) {
                if (_activePanPointer == null) {
                  _updatePointerPosition(null);
                }
              },
              child: Listener(
                key: const Key('map-canvas-input'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) => _startInteraction(event, layout),
                onPointerMove: (event) => _updateInteraction(event, layout),
                onPointerUp: (event) =>
                    _stopInteraction(event, cancelled: false),
                onPointerCancel: (event) =>
                    _stopInteraction(event, cancelled: true),
                onPointerSignal: (event) => _handlePointerSignal(event, layout),
                child: Semantics(
                  label:
                      'Map canvas, ${widget.mapWidth} by '
                      '${widget.mapHeight} tiles, '
                      '${renderMode.semanticLabel}, '
                      '${terrainDisplaySummary?.unsupportedTileCount ?? 0} '
                      'unsupported tiles, '
                      '${widget.editingTool.name} tool, '
                      '${(_zoom * 100).round()} percent zoom',
                  child: Stack(
                    clipBehavior: Clip.hardEdge,
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          key: const Key('map-canvas-repaint-boundary'),
                          child: CustomPaint(
                            key: const Key('map-canvas-paint'),
                            painter: MapCanvasPainter(
                              layout: layout,
                              rawTileValues: terrainValues,
                              analysisView: widget.analysisView,
                              analysisMode: widget.analysisMode,
                              rangeProjection: widget.rangeProjection,
                              powerField: widget.powerField,
                              showLayoutPower: widget.showLayoutPower,
                              distanceMeasurement: widget.distanceMeasurement,
                              terrainTextures:
                                  widget.terrainTextureState.textures,
                              unsupportedRawValues: widget
                                  .terrainTextureState
                                  .unsupportedRawValues,
                              objectTextures:
                                  widget.objectSpriteTextureState.textures,
                              onPaintMeasured: widget.onPaintMeasured,
                              fogValues: widget.fogValues,
                              fogPlayer: widget.fogPlayer,
                              selectedTile: widget.selectedTile,
                              rectanglePreview: rectanglePreview,
                              placementGhost: widget.placementGhost,
                              placementIsBlocked: placementIssue != null,
                              placementGhostPixel: ghostPoint,
                              gridVisible: widget.gridVisible,
                              gridSpacingPixels: widget.gridSpacingPixels,
                              placementGhostTile: coordinate == null
                                  ? null
                                  : TerrainTileCoordinate(
                                      x: coordinate.tileX,
                                      y: coordinate.tileY,
                                    ),
                              layerScene: widget.layerScene,
                              selectionRegionPreview: selectionRegionPreview,
                              selectionMovePreview: selectionMovePreview,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        top: 12,
                        right: viewportSize.width / 2 + 4,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _CanvasBadge(
                            key: const Key('map-canvas-visible-region'),
                            icon: Icons.crop_free_rounded,
                            label:
                                'Visible '
                                '${layout.visibleTiles.left},'
                                '${layout.visibleTiles.top}–'
                                '${layout.visibleTiles.rightExclusive},'
                                '${layout.visibleTiles.bottomExclusive}',
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        top: 12,
                        left: viewportSize.width / 2 + 4,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _CanvasBadge(
                            key: const Key('map-canvas-grid-scale'),
                            icon: Icons.grid_4x4_rounded,
                            label: !widget.gridVisible
                                ? context.l10n.placementGridHidden
                                : widget.gridSpacingPixels == null
                                ? 'Grid ${layout.gridStep} tile'
                                : '${context.l10n.placementGrid} ${widget.gridSpacingPixels} px',
                          ),
                        ),
                      ),
                      if (viewportSize.width >= 480 &&
                          viewportSize.height >= 240)
                        Positioned(
                          right: 12,
                          top: 48,
                          child: GestureDetector(
                            key: const Key('map-minimap'),
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (e) =>
                                _navigateMinimap(e.localPosition, layout),
                            onPanUpdate: (e) =>
                                _navigateMinimap(e.localPosition, layout),
                            child: RepaintBoundary(
                              child: CustomPaint(
                                size: const Size(144, 108),
                                painter: _MinimapPainter(
                                  layout: layout,
                                  values: terrainValues,
                                  textures: widget.terrainTextureState.textures,
                                  scene: widget.layerScene,
                                  fog: widget.fogValues,
                                  player: widget.fogPlayer,
                                ),
                              ),
                            ),
                          ),
                        ),
                      if (placementIssue != null)
                        Positioned(
                          left: 12,
                          top: 48,
                          right:
                              viewportSize.width >= 480 &&
                                  viewportSize.height >= 240
                              ? 168
                              : 12,
                          child: IgnorePointer(
                            child: Semantics(
                              liveRegion: true,
                              label: placementIssue,
                              child: Container(
                                key: const Key('map-canvas-placement-issue'),
                                padding: const EdgeInsets.all(8),
                                color: Theme.of(
                                  context,
                                ).colorScheme.errorContainer,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.block, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        ghost?.issueText?.call(
                                              placementIssue,
                                            ) ??
                                            placementIssue,
                                        maxLines: viewportSize.height < 320
                                            ? 2
                                            : 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: Theme.of(
                                                context,
                                              ).colorScheme.onErrorContainer,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        left: 12,
                        bottom: 12,
                        right: viewportSize.width < 720
                            ? 132
                            : viewportSize.width * 0.72,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _CanvasBadge(
                            key: const Key('map-canvas-render-mode'),
                            icon: renderMode.icon,
                            label: renderMode.label,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: viewportSize.width < 720 ? 48 : 12,
                        left: viewportSize.width < 720
                            ? 12
                            : viewportSize.width * 0.28 + 12,
                        right: viewportSize.width < 720 ? 12 : 132,
                        child: Align(
                          child: _CanvasBadge(
                            key: const Key('map-canvas-coordinate'),
                            icon: Icons.my_location_rounded,
                            label: coordinate == null
                                ? 'Tile — · Pixel —'
                                : 'Tile ${coordinate.tileX},${coordinate.tileY}'
                                      ' · Pixel ${coordinate.pixelX},'
                                      '${coordinate.pixelY}',
                          ),
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: _CanvasZoomControls(
                          zoom: _zoom,
                          canZoomOut: _zoom > _minimumZoom,
                          canZoomIn: _zoom < _maximumZoom,
                          onZoomOut: () => _zoomAt(
                            _zoom / _zoomStep,
                            layout.viewportSize.center(Offset.zero),
                            layout,
                          ),
                          onFit: () {
                            if (_activeEditPointer != null &&
                                widget.editingTool ==
                                    TerrainEditingTool.brush) {
                              widget.onBrushStrokeCancelled?.call();
                            }
                            setState(
                              () => _navigateBounds(
                                layout.viewportSize,
                                0,
                                0,
                                widget.mapWidth * 32,
                                widget.mapHeight * 32,
                                fit: true,
                              ),
                            );
                          },
                          onZoomIn: () => _zoomAt(
                            _zoom * _zoomStep,
                            layout.viewportSize.center(Offset.zero),
                            layout,
                          ),
                        ),
                      ),
                      if (_focusNode.hasPrimaryFocus &&
                          _keyboardTile != null &&
                          !widget.isObjectPlacementActive)
                        _cursorOverlay(layout, _keyboardTile!),
                      if (_focusNode.hasPrimaryFocus)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              key: const Key('map-canvas-focus'),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.primary,
                                  width: MediaQuery.highContrastOf(context)
                                      ? 4
                                      : 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _handlePointerSignal(PointerSignalEvent event, MapCanvasLayout layout) {
    if (event is! PointerScrollEvent) {
      return;
    }

    final scrollAmount = event.scrollDelta.dy != 0
        ? event.scrollDelta.dy
        : event.scrollDelta.dx;
    if (scrollAmount == 0) {
      return;
    }

    _zoomAt(
      scrollAmount < 0 ? _zoom * _zoomStep : _zoom / _zoomStep,
      event.localPosition,
      layout,
    );
  }

  TerrainTileDisplaySummary? _displaySummaryFor(
    List<int>? rawTileValues,
    List<int> unsupportedRawValues,
  ) {
    if (identical(rawTileValues, _summarizedRawTileValues) &&
        identical(unsupportedRawValues, _summarizedUnsupportedRawValues)) {
      return _terrainDisplaySummary;
    }
    _summarizedRawTileValues = rawTileValues;
    _summarizedUnsupportedRawValues = unsupportedRawValues;
    _terrainDisplaySummary = rawTileValues == null
        ? null
        : TerrainTileDisplaySummary.fromRawValues(
            rawTileValues,
            unsupportedRawValues: unsupportedRawValues,
          );
    return _terrainDisplaySummary;
  }

  _MapCanvasRenderMode _renderModeFor({
    required List<int>? terrainValues,
    required TerrainTileDisplaySummary? terrainDisplaySummary,
  }) {
    if (terrainValues == null || terrainDisplaySummary == null) {
      return const _MapCanvasRenderMode(
        icon: Icons.border_all_rounded,
        label: 'Geometry only',
        semanticLabel: 'geometry preview',
      );
    }

    final textureState = widget.terrainTextureState;
    final readyCount = textureState.textures.length;
    if (textureState.isLoading) {
      return _MapCanvasRenderMode(
        icon: Icons.hourglass_top_rounded,
        label: readyCount == 0
            ? 'Loading StarCraft tiles'
            : 'Loading StarCraft tiles · $readyCount ready',
        semanticLabel: 'StarCraft terrain loading',
      );
    }
    if (readyCount > 0) {
      final fallbackCount = textureState.fallbackRawValues.length;
      return _MapCanvasRenderMode(
        icon: fallbackCount == 0
            ? Icons.landscape_rounded
            : Icons.warning_amber_rounded,
        label: fallbackCount == 0
            ? 'StarCraft tiles'
            : 'StarCraft tiles · $fallbackCount fallback',
        semanticLabel: fallbackCount == 0
            ? 'StarCraft terrain'
            : 'StarCraft terrain with fallback tiles',
      );
    }
    return _MapCanvasRenderMode(
      icon: terrainDisplaySummary.hasUnsupportedTiles
          ? Icons.warning_amber_rounded
          : Icons.texture_rounded,
      label: terrainDisplaySummary.hasUnsupportedTiles
          ? 'Raw fallback · '
                '${terrainDisplaySummary.unsupportedTileCount} unsupported'
          : 'Raw fallback',
      semanticLabel: 'raw terrain fallback',
    );
  }

  void _zoomAt(
    double requestedZoom,
    Offset focalPoint,
    MapCanvasLayout layout,
  ) {
    final zoom = requestedZoom.clamp(_minimumZoom, _maximumZoom).toDouble();
    if (zoom == _zoom) {
      return;
    }

    final tileX = (focalPoint.dx - layout.mapRect.left) / layout.tileExtent;
    final tileY = (focalPoint.dy - layout.mapRect.top) / layout.tileExtent;
    final tileExtent = layout.baseTileExtent * zoom;
    final centeredLeft =
        (layout.viewportSize.width - widget.mapWidth * tileExtent) / 2;
    final centeredTop =
        (layout.viewportSize.height - widget.mapHeight * tileExtent) / 2;

    setState(() {
      _zoom = zoom;
      _keyboardTile = null;
      _requestedPan = Offset(
        focalPoint.dx - tileX * tileExtent - centeredLeft,
        focalPoint.dy - tileY * tileExtent - centeredTop,
      );
      _pointerPosition = focalPoint;
    });
  }

  MouseCursor get _cursor {
    if (_activePanPointer != null) {
      return SystemMouseCursors.grabbing;
    }
    if (widget.isObjectPlacementActive) {
      return SystemMouseCursors.copy;
    }
    return switch (widget.editingTool) {
      TerrainEditingTool.select => SystemMouseCursors.precise,
      TerrainEditingTool.brush => SystemMouseCursors.click,
      TerrainEditingTool.rectangle => SystemMouseCursors.precise,
    };
  }

  void _navigateMinimap(Offset p, MapCanvasLayout layout) {
    if (_activeEditPointer != null || _activePanPointer != null) return;
    setState(() {
      _requestedPan = Offset(
        (widget.mapWidth / 2 - p.dx.clamp(0, 144) / 144 * widget.mapWidth) *
            layout.tileExtent,
        (widget.mapHeight / 2 - p.dy.clamp(0, 108) / 108 * widget.mapHeight) *
            layout.tileExtent,
      );
    });
  }

  void _startInteraction(PointerDownEvent event, MapCanvasLayout layout) {
    // Overlay controls share the input listener; their clicks must never paint.
    if (event.localPosition.dx >= layout.viewportSize.width - 168 &&
        event.localPosition.dy >= layout.viewportSize.height - 52) {
      return;
    }
    if (layout.viewportSize.width >= 480 &&
        layout.viewportSize.height >= 240 &&
        Rect.fromLTWH(
          layout.viewportSize.width - 156,
          48,
          144,
          108,
        ).contains(event.localPosition)) {
      return;
    }
    _focusNode.requestFocus();
    _keyboardTile = null;
    _updatePointerPosition(event.localPosition);

    if (event.buttons & kSecondaryMouseButton != 0) {
      if (_activeEditPointer == null &&
          widget.editingTool == TerrainEditingTool.select &&
          !widget.isObjectPlacementActive) {
        final coordinate = layout.coordinateAt(event.localPosition);
        if (coordinate != null) {
          widget.onOverlapSelectionRequested?.call(
            MapCanvasOverlapRequest(
              coordinate: coordinate,
              globalPosition: event.position,
            ),
          );
        }
      }
      return;
    }

    final isMiddleButton = event.buttons & kMiddleMouseButton != 0;
    final isSpacePrimary =
        event.buttons & kPrimaryMouseButton != 0 &&
        HardwareKeyboard.instance.isLogicalKeyPressed(LogicalKeyboardKey.space);
    if (!isMiddleButton && !isSpacePrimary) {
      if (event.buttons & kPrimaryMouseButton != 0) {
        _startEditGesture(event, layout);
      }
      return;
    }

    setState(() {
      _activePanPointer = event.pointer;
      _dragStartPosition = event.localPosition;
      _dragStartPan = layout.panOffset;
    });
  }

  void _startEditGesture(PointerDownEvent event, MapCanvasLayout layout) {
    final coordinate = layout.coordinateAt(event.localPosition);
    if (coordinate == null) {
      return;
    }
    final tile = TerrainTileCoordinate(
      x: coordinate.tileX,
      y: coordinate.tileY,
    );

    switch (widget.editingTool) {
      case TerrainEditingTool.select:
        setState(() {
          _activeEditPointer = event.pointer;
          _selectionStart = coordinate;
          // Keep the displayed result across rebuilds until this gesture ends.
          final displayed = _renderedPlacement;
          _pressedPlacement =
              displayed != null &&
                  displayed.input ==
                      (x: coordinate.pixelX, y: coordinate.pixelY)
              ? displayed
              : widget.placementGhost?.inspectPlacement?.call(
                  coordinate.pixelX,
                  coordinate.pixelY,
                );
          _selectionEnd = coordinate;
          _selectionStartPosition = event.localPosition;
          _selectionAdditive =
              HardwareKeyboard.instance.isControlPressed ||
              HardwareKeyboard.instance.isShiftPressed;
          _selectionCycle = HardwareKeyboard.instance.isAltPressed;
          _selectionMovesObjects =
              !widget.isObjectPlacementActive &&
              !_selectionCycle &&
              _isSelectedObjectAt(coordinate);
          _selectionDragged = false;
        });
      case TerrainEditingTool.brush:
        final onBrushStroke = widget.onBrushStroke;
        if (onBrushStroke == null) {
          return;
        }
        widget.onBrushStrokeStarted?.call();
        setState(() {
          _activeEditPointer = event.pointer;
          _lastBrushTile = tile;
        });
        onBrushStroke([tile]);
      case TerrainEditingTool.rectangle:
        if (widget.onRectangleFilled == null) {
          return;
        }
        setState(() {
          _activeEditPointer = event.pointer;
          _rectangleStart = tile;
          _rectangleEnd = tile;
        });
    }
  }

  void _updateInteraction(PointerMoveEvent event, MapCanvasLayout layout) {
    if (_activePanPointer == event.pointer &&
        _dragStartPosition != null &&
        _dragStartPan != null) {
      setState(() {
        _requestedPan =
            _dragStartPan! + event.localPosition - _dragStartPosition!;
        _pointerPosition = event.localPosition;
      });
      return;
    }

    if (_activeEditPointer != event.pointer) {
      _updatePointerPosition(event.localPosition);
      return;
    }

    final coordinate = layout.coordinateAt(event.localPosition);
    if (coordinate == null) {
      _updatePointerPosition(event.localPosition);
      return;
    }
    final tile = TerrainTileCoordinate(
      x: coordinate.tileX,
      y: coordinate.tileY,
    );

    switch (widget.editingTool) {
      case TerrainEditingTool.select:
        final startPosition = _selectionStartPosition;
        setState(() {
          _selectionEnd = coordinate;
          _pointerPosition = event.localPosition;
          if (startPosition != null &&
              (event.localPosition - startPosition).distance >= 3) {
            _selectionDragged = true;
          }
        });
      case TerrainEditingTool.brush:
        final previous = _lastBrushTile;
        if (previous == null || previous == tile) {
          _updatePointerPosition(event.localPosition);
          return;
        }
        setState(() {
          _lastBrushTile = tile;
          _pointerPosition = event.localPosition;
        });
        widget.onBrushStroke?.call(_tileLine(previous, tile).skip(1).toList());
      case TerrainEditingTool.rectangle:
        if (_rectangleEnd == tile) {
          _updatePointerPosition(event.localPosition);
          return;
        }
        setState(() {
          _rectangleEnd = tile;
          _pointerPosition = event.localPosition;
        });
    }
  }

  void _stopInteraction(PointerEvent event, {required bool cancelled}) {
    if (_activePanPointer == event.pointer) {
      setState(() {
        _activePanPointer = null;
        _dragStartPosition = null;
        _dragStartPan = null;
        _pointerPosition = event.localPosition;
      });
      return;
    }

    if (_activeEditPointer != event.pointer) {
      return;
    }
    if (widget.editingTool == TerrainEditingTool.select) {
      if (!cancelled) {
        final start = _selectionStart;
        final end = _selectionEnd;
        if (start != null && end != null) {
          if (_selectionMovesObjects && _selectionDragged) {
            final request = MapCanvasMoveRequest(
              dx: end.pixelX - start.pixelX,
              dy: end.pixelY - start.pixelY,
            );
            if (!request.isZero) {
              widget.onSelectedObjectsMoved?.call(request);
            }
          } else if (_selectionDragged) {
            widget.onSelectionRegionRequested?.call(
              MapCanvasSelectionRegionRequest(
                region: MapLayerPixelRegion.fromCorners(
                  firstX: start.pixelX,
                  firstY: start.pixelY,
                  secondX: end.pixelX,
                  secondY: end.pixelY,
                ),
                additive: _selectionAdditive,
              ),
            );
          } else {
            widget.onSelectionRequested?.call(
              MapCanvasSelectionRequest(
                coordinate: start,
                placement: _pressedPlacement,
                additive: _selectionAdditive,
                cycle: _selectionCycle,
              ),
            );
            widget.onCanvasSelected?.call(start);
            widget.onTileSelected?.call(
              TerrainTileCoordinate(x: start.tileX, y: start.tileY),
            );
          }
        }
      }
      _cancelEditGesture(pointerPosition: event.localPosition);
      return;
    }
    if (widget.editingTool == TerrainEditingTool.brush) {
      if (cancelled) {
        widget.onBrushStrokeCancelled?.call();
      } else {
        widget.onBrushStrokeEnded?.call();
      }
    }
    final start = _rectangleStart;
    final end = _rectangleEnd;
    if (!cancelled &&
        widget.editingTool == TerrainEditingTool.rectangle &&
        start != null &&
        end != null) {
      widget.onRectangleFilled?.call(TerrainTileRegion.fromCorners(start, end));
    }
    _cancelEditGesture(pointerPosition: event.localPosition);
  }

  Widget _cursorOverlay(MapCanvasLayout layout, TerrainTileCoordinate tile) {
    final extent = layout.tileExtent;
    return Positioned(
      left: layout.mapRect.left + tile.x * extent,
      top: layout.mapRect.top + tile.y * extent,
      width: extent,
      height: extent,
      child: IgnorePointer(
        child: Semantics(
          liveRegion: true,
          label: 'X ${tile.x}, Y ${tile.y}',
          child: DecoratedBox(
            key: const Key('map-keyboard-tile'),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.yellow, width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black,
                  spreadRadius: 1,
                  blurStyle: BlurStyle.outer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _moveTile(LogicalKeyboardKey key, MapCanvasLayout layout) {
    final delta = switch (key) {
      LogicalKeyboardKey.arrowLeft => (-1, 0),
      LogicalKeyboardKey.arrowRight => (1, 0),
      LogicalKeyboardKey.arrowUp => (0, -1),
      LogicalKeyboardKey.arrowDown => (0, 1),
      LogicalKeyboardKey.home => (0, 0),
      _ => null,
    };
    if (delta == null) return false;
    final center = layout.coordinateAt(layout.viewportSize.center(Offset.zero));
    if (center == null) return false;
    final previous = key == LogicalKeyboardKey.home ? null : _keyboardTile;
    final tile = TerrainTileCoordinate(
      x: ((previous?.x ?? center.tileX) + delta.$1).clamp(
        0,
        widget.mapWidth - 1,
      ),
      y: ((previous?.y ?? center.tileY) + delta.$2).clamp(
        0,
        widget.mapHeight - 1,
      ),
    );
    final extent = layout.tileExtent;
    final left = layout.mapRect.left + tile.x * extent;
    final top = layout.mapRect.top + tile.y * extent;
    double adjust(double start, double limit) =>
        start < 0 ? -start : math.min(0, limit - start - extent);
    setState(() {
      _keyboardTile = tile;
      _requestedPan =
          layout.panOffset +
          Offset(
            adjust(left, layout.viewportSize.width),
            adjust(top, layout.viewportSize.height),
          );
    });
    return true;
  }

  bool _applyTile(TerrainTileCoordinate tile) {
    if (widget.editingTool == TerrainEditingTool.brush) {
      final paint = widget.onBrushStroke;
      if (paint == null) return false;
      widget.onBrushStrokeStarted?.call();
      try {
        paint([tile]);
        widget.onBrushStrokeEnded?.call();
      } catch (_) {
        widget.onBrushStrokeCancelled?.call();
        rethrow;
      }
      return true;
    }
    if (widget.editingTool != TerrainEditingTool.select) return false;
    final point = MapCanvasPointerCoordinate(
      tileX: tile.x,
      tileY: tile.y,
      pixelX: tile.x * 32 + 16,
      pixelY: tile.y * 32 + 16,
    );
    widget.onSelectionRequested?.call(
      MapCanvasSelectionRequest(coordinate: point, additive: false),
    );
    widget.onCanvasSelected?.call(point);
    widget.onTileSelected?.call(tile);
    return true;
  }

  KeyEventResult _handleKeyEvent(
    FocusNode node,
    KeyEvent event,
    MapCanvasLayout layout,
  ) {
    final keyboard = HardwareKeyboard.instance;
    if (node.hasPrimaryFocus &&
        _activeEditPointer == null &&
        _activePanPointer == null &&
        !widget.isObjectPlacementActive &&
        !keyboard.isAltPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isShiftPressed &&
        (event is KeyDownEvent || event is KeyRepeatEvent)) {
      if (keyboard.isControlPressed && _moveTile(event.logicalKey, layout)) {
        return KeyEventResult.handled;
      }
      final tile = _keyboardTile;
      if (tile != null &&
          !keyboard.isControlPressed &&
          event.logicalKey == LogicalKeyboardKey.escape) {
        setState(() => _keyboardTile = null);
        return KeyEventResult.handled;
      }
      if (!keyboard.isControlPressed &&
          tile != null &&
          event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.enter &&
          _applyTile(tile)) {
        return KeyEventResult.handled;
      }
    }
    if (node.hasPrimaryFocus &&
        (event is KeyDownEvent || event is KeyRepeatEvent) &&
        _activeEditPointer == null &&
        _activePanPointer == null &&
        !keyboard.isControlPressed &&
        !keyboard.isMetaPressed &&
        !keyboard.isAltPressed &&
        !widget.isObjectPlacementActive) {
      final key = event.logicalKey;
      final step = keyboard.isShiftPressed ? 128.0 : 32.0;
      final shift = switch (key) {
        LogicalKeyboardKey.arrowLeft => Offset(step, 0),
        LogicalKeyboardKey.arrowRight => Offset(-step, 0),
        LogicalKeyboardKey.arrowUp => Offset(0, step),
        LogicalKeyboardKey.arrowDown => Offset(0, -step),
        _ => null,
      };
      if (shift != null && _zoom > 1) {
        setState(() {
          _keyboardTile = null;
          _requestedPan = layout.panOffset + shift;
        });
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.home) {
        _resetCamera();
        return KeyEventResult.handled;
      }
      final factor = switch (key) {
        LogicalKeyboardKey.equal ||
        LogicalKeyboardKey.add ||
        LogicalKeyboardKey.numpadAdd => _zoomStep,
        LogicalKeyboardKey.minus ||
        LogicalKeyboardKey.numpadSubtract => 1 / _zoomStep,
        _ => null,
      };
      if (factor != null) {
        _zoomAt(
          _zoom * factor,
          layout.viewportSize.center(Offset.zero),
          layout,
        );
        return KeyEventResult.handled;
      }
    }
    if (event is KeyDownEvent &&
        _activeEditPointer == null &&
        !widget.isObjectPlacementActive &&
        !HardwareKeyboard.instance.isControlPressed &&
        !HardwareKeyboard.instance.isAltPressed &&
        widget.onEditingToolRequested != null) {
      final tool = switch (event.logicalKey) {
        LogicalKeyboardKey.keyV => TerrainEditingTool.select,
        LogicalKeyboardKey.keyB => TerrainEditingTool.brush,
        LogicalKeyboardKey.keyR => TerrainEditingTool.rectangle,
        _ => null,
      };
      if (tool != null) {
        widget.onEditingToolRequested!(tool);
        return KeyEventResult.handled;
      }
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _activeEditPointer != null) {
      if (widget.editingTool == TerrainEditingTool.brush) {
        widget.onBrushStrokeCancelled?.call();
      }
      _cancelEditGesture();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        widget.editingTool == TerrainEditingTool.select &&
        !widget.isObjectPlacementActive &&
        widget.onSelectionCleared != null) {
      widget.onSelectionCleared!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _cancelEditGesture({bool notify = true, Offset? pointerPosition}) {
    void cancel() {
      _activeEditPointer = null;
      _lastBrushTile = null;
      _rectangleStart = null;
      _rectangleEnd = null;
      _selectionStart = null;
      _pressedPlacement = null;
      _selectionEnd = null;
      _selectionStartPosition = null;
      _selectionAdditive = false;
      _selectionCycle = false;
      _selectionMovesObjects = false;
      _selectionDragged = false;
      if (pointerPosition != null) {
        _pointerPosition = pointerPosition;
      }
    }

    if (notify && mounted) {
      setState(cancel);
    } else {
      cancel();
    }
  }

  bool _isSelectedObjectAt(MapCanvasPointerCoordinate coordinate) {
    final scene = widget.layerScene;
    if (scene == null || scene.selections.isEmpty) {
      return false;
    }
    final selected = scene.selectedObjects;
    for (final point in scene.points) {
      if (!selected.contains(point.object)) {
        continue;
      }
      final dx = point.pixelX - coordinate.pixelX;
      final dy = point.pixelY - coordinate.pixelY;
      if (dx * dx + dy * dy <= 16 * 16) {
        return true;
      }
    }
    return scene.regions.any(
      (region) =>
          selected.contains(region.object) &&
          region.contains(coordinate.pixelX, coordinate.pixelY),
    );
  }

  void _updatePointerPosition(Offset? position) {
    if (_pointerPosition == position) {
      return;
    }
    setState(() {
      _pointerPosition = position;
    });
  }

  void _resetCamera({bool notify = true}) {
    void reset() {
      _keyboardTile = null;
      _zoom = 1;
      _requestedPan = Offset.zero;
      _pointerPosition = null;
      _activePanPointer = null;
      _dragStartPosition = null;
      _dragStartPan = null;
      _activeEditPointer = null;
      _lastBrushTile = null;
      _rectangleStart = null;
      _rectangleEnd = null;
    }

    if (notify) {
      setState(reset);
    } else {
      reset();
    }
  }

  void _navigateBounds(
    Size viewport,
    int left,
    int top,
    int right,
    int bottom, {
    required bool fit,
  }) {
    _keyboardTile = null;
    _cancelEditGesture(notify: false);
    _activePanPointer = null;
    if (fit) {
      final fitted = MapCanvasLayout.view(
        viewportSize: viewport,
        mapWidth: widget.mapWidth,
        mapHeight: widget.mapHeight,
        zoom: 1,
        contentPadding: widget.contentPadding,
        maximumTileExtent: widget.maximumTileExtent,
      );
      final sx =
          math.max(1.0, viewport.width - widget.contentPadding * 2) /
          math.max(32, right - left);
      final sy =
          math.max(1.0, viewport.height - widget.contentPadding * 2) /
          math.max(32, bottom - top);
      final fullMap =
          left == 0 &&
          top == 0 &&
          right == widget.mapWidth * 32 &&
          bottom == widget.mapHeight * 32;
      _zoom = (math.min(sx, sy) * 32 / fitted.baseTileExtent).clamp(
        _minimumZoom,
        fullMap ? 1 : _maximumZoom,
      );
    }
    final base = MapCanvasLayout.view(
      viewportSize: viewport,
      mapWidth: widget.mapWidth,
      mapHeight: widget.mapHeight,
      zoom: _zoom,
      contentPadding: widget.contentPadding,
      maximumTileExtent: widget.maximumTileExtent,
    );
    _requestedPan =
        viewport.center(Offset.zero) -
        base.mapRect.topLeft -
        Offset((left + right) / 2, (top + bottom) / 2) * (base.tileExtent / 32);
  }
}

final class _MapCanvasRenderMode {
  const _MapCanvasRenderMode({
    required this.icon,
    required this.label,
    required this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String semanticLabel;
}

class MapCanvasLayout {
  const MapCanvasLayout({
    required this.viewportSize,
    required this.mapWidth,
    required this.mapHeight,
    required this.mapRect,
    required this.baseTileExtent,
    required this.tileExtent,
    required this.zoom,
    required this.panOffset,
    required this.visibleTiles,
    required this.gridStep,
  });

  factory MapCanvasLayout.fit({
    required Size viewportSize,
    required int mapWidth,
    required int mapHeight,
    double contentPadding = 24,
    double maximumTileExtent = 32,
  }) {
    return MapCanvasLayout.view(
      viewportSize: viewportSize,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      contentPadding: contentPadding,
      maximumTileExtent: maximumTileExtent,
    );
  }

  factory MapCanvasLayout.view({
    required Size viewportSize,
    required int mapWidth,
    required int mapHeight,
    double zoom = 1,
    Offset panOffset = Offset.zero,
    double contentPadding = 24,
    double maximumTileExtent = 32,
  }) {
    if (mapWidth <= 0) {
      throw RangeError.value(
        mapWidth,
        'mapWidth',
        'Must be greater than zero.',
      );
    }
    if (mapHeight <= 0) {
      throw RangeError.value(
        mapHeight,
        'mapHeight',
        'Must be greater than zero.',
      );
    }
    if (viewportSize.width <= 0 || viewportSize.height <= 0) {
      throw ArgumentError.value(
        viewportSize,
        'viewportSize',
        'Both dimensions must be greater than zero.',
      );
    }
    if (contentPadding < 0) {
      throw RangeError.value(
        contentPadding,
        'contentPadding',
        'Cannot be negative.',
      );
    }
    if (maximumTileExtent <= 0) {
      throw RangeError.value(
        maximumTileExtent,
        'maximumTileExtent',
        'Must be greater than zero.',
      );
    }
    if (!zoom.isFinite || zoom <= 0) {
      throw RangeError.value(zoom, 'zoom', 'Must be finite and positive.');
    }
    if (!panOffset.dx.isFinite || !panOffset.dy.isFinite) {
      throw ArgumentError.value(
        panOffset,
        'panOffset',
        'Both dimensions must be finite.',
      );
    }

    final availableWidth = math.max(
      1.0,
      viewportSize.width - contentPadding * 2,
    );
    final availableHeight = math.max(
      1.0,
      viewportSize.height - contentPadding * 2,
    );
    final baseTileExtent = math.min(
      maximumTileExtent,
      math.min(availableWidth / mapWidth, availableHeight / mapHeight),
    );
    final tileExtent = baseTileExtent * zoom;
    final mapPixelWidth = mapWidth * tileExtent;
    final mapPixelHeight = mapHeight * tileExtent;
    final centeredMapRect = Rect.fromLTWH(
      (viewportSize.width - mapPixelWidth) / 2,
      (viewportSize.height - mapPixelHeight) / 2,
      mapPixelWidth,
      mapPixelHeight,
    );
    final constrainedPan = _constrainPanOffset(
      requestedPan: panOffset,
      centeredMapRect: centeredMapRect,
      viewportSize: viewportSize,
      contentPadding: contentPadding,
    );
    final mapRect = centeredMapRect.shift(constrainedPan);
    final viewportRect = Offset.zero & viewportSize;
    final visibleRect = mapRect.intersect(viewportRect);
    final visibleTiles = _visibleTileBounds(
      visibleRect: visibleRect,
      mapRect: mapRect,
      tileExtent: tileExtent,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
    );

    return MapCanvasLayout(
      viewportSize: viewportSize,
      mapWidth: mapWidth,
      mapHeight: mapHeight,
      mapRect: mapRect,
      baseTileExtent: baseTileExtent,
      tileExtent: tileExtent,
      zoom: zoom,
      panOffset: constrainedPan,
      visibleTiles: visibleTiles,
      gridStep: _gridStepFor(
        tileExtent: tileExtent,
        maximumDimension: math.max(mapWidth, mapHeight),
      ),
    );
  }

  final Size viewportSize;
  final int mapWidth;
  final int mapHeight;
  final Rect mapRect;
  final double baseTileExtent;
  final double tileExtent;
  final double zoom;
  final Offset panOffset;
  final MapCanvasVisibleTiles visibleTiles;
  final int gridStep;

  MapCanvasPointerCoordinate? coordinateAt(Offset viewportPosition) {
    if (!mapRect.contains(viewportPosition)) {
      return null;
    }

    final pixelX = ((viewportPosition.dx - mapRect.left) / tileExtent * 32)
        .floor();
    final pixelY = ((viewportPosition.dy - mapRect.top) / tileExtent * 32)
        .floor();
    final maximumPixelX = mapWidth * 32 - 1;
    final maximumPixelY = mapHeight * 32 - 1;
    final boundedPixelX = pixelX.clamp(0, maximumPixelX).toInt();
    final boundedPixelY = pixelY.clamp(0, maximumPixelY).toInt();
    return MapCanvasPointerCoordinate(
      tileX: boundedPixelX ~/ 32,
      tileY: boundedPixelY ~/ 32,
      pixelX: boundedPixelX,
      pixelY: boundedPixelY,
    );
  }
}

class MapCanvasPointerCoordinate {
  const MapCanvasPointerCoordinate({
    required this.tileX,
    required this.tileY,
    required this.pixelX,
    required this.pixelY,
  });

  final int tileX;
  final int tileY;
  final int pixelX;
  final int pixelY;
}

final class MapCanvasOverlapRequest {
  const MapCanvasOverlapRequest({
    required this.coordinate,
    required this.globalPosition,
  });
  final MapCanvasPointerCoordinate coordinate;
  final Offset globalPosition;
}

final class MapCanvasSelectionRequest {
  const MapCanvasSelectionRequest({
    this.placement,
    required this.coordinate,
    required this.additive,
    this.cycle = false,
  });

  final MapCanvasPointerCoordinate coordinate;
  final CatalogPlacementPreview? placement;
  final bool additive;
  final bool cycle;
}

final class MapCanvasSelectionRegionRequest {
  const MapCanvasSelectionRegionRequest({
    required this.region,
    required this.additive,
  });

  final MapLayerPixelRegion region;
  final bool additive;
}

final class MapCanvasMoveRequest {
  const MapCanvasMoveRequest({required this.dx, required this.dy});

  final int dx;
  final int dy;

  bool get isZero => dx == 0 && dy == 0;
}

class MapCanvasVisibleTiles {
  const MapCanvasVisibleTiles({
    required this.left,
    required this.top,
    required this.rightExclusive,
    required this.bottomExclusive,
  });

  final int left;
  final int top;
  final int rightExclusive;
  final int bottomExclusive;

  int get width => math.max(0, rightExclusive - left);

  int get height => math.max(0, bottomExclusive - top);

  int get tileCount => width * height;

  bool get isEmpty => left >= rightExclusive || top >= bottomExclusive;
}

/// The footprint the active catalog placement will cover, drawn under the
/// cursor so the user sees where a click lands before committing.
final class MapCanvasPlacementGhost {
  const MapCanvasPlacementGhost({
    this.inspectPlacement,
    this.tileWidth = 1,
    this.tileHeight = 1,
    this.issueCodeAt,
    this.issueCodeAtPixel,
    this.pointAt,
    this.pointWidthPixels = 32,
    this.pointHeightPixels = 32,
    this.issueText,
  }) : assert(tileWidth > 0),
       assert(tileHeight > 0);

  final int tileWidth;
  final int tileHeight;

  /// Read-only application validation at the footprint origin, never in paint.
  final String? Function(int originTileX, int originTileY)? issueCodeAt;

  /// Exact point validation for catalog objects; preferred over tile callbacks.
  final String? Function(int pixelX, int pixelY)? issueCodeAtPixel;
  final CatalogPlacementPreview Function(int x, int y)? inspectPlacement;
  final ({int x, int y}) Function(int pixelX, int pixelY)? pointAt;
  final int pointWidthPixels;
  final int pointHeightPixels;
  final String Function(String code)? issueText;

  /// The footprint origin for a ghost centred on [tileX], [tileY].
  int originX(int tileX) => tileX - tileWidth ~/ 2;

  int originY(int tileY) => tileY - tileHeight ~/ 2;
}

// Terrain cells do not overlap. Group only complete, square textures and
// flush before overlays so fog, markers and selection keep their draw order.
class _TileBatch {
  _TileBatch(this.texture, [this.aspect = 1]);
  final TerrainTileTexture texture;
  final double aspect;
  final transforms = Float32List(4 * 512);
  final sources = Float32List(4 * 512);
  int used = 0;

  void add(Canvas canvas, Paint paint, double x, double y, double extent) {
    transforms[used] = extent / texture.width;
    transforms[used + 2] = x;
    transforms[used + 3] = y;
    sources[used + 2] = texture.width.toDouble();
    sources[used + 3] = texture.height.toDouble();
    used += 4;
    if (used == transforms.length) flush(canvas, paint);
  }

  void flush(Canvas canvas, Paint paint) {
    if (used == 0) return;
    if (aspect != 1) {
      canvas.save();
      canvas.scale(1, aspect);
    }
    canvas.drawRawAtlas(
      texture.image,
      Float32List.sublistView(transforms, 0, used),
      Float32List.sublistView(sources, 0, used),
      null,
      null,
      null,
      paint,
    );
    if (aspect != 1) canvas.restore();
    used = 0;
  }
}

class _MinimapPainter extends CustomPainter {
  _MinimapPainter({
    required this.layout,
    required this.values,
    required this.textures,
    required this.scene,
    required this.fog,
    required this.player,
  });
  final MapCanvasLayout layout;
  final List<int>? values, fog;
  final int? player;
  final Map<int, TerrainTileTexture> textures;
  final MapLayerScene? scene;
  @override
  void paint(Canvas canvas, Size size) {
    final w = layout.mapWidth, h = layout.mapHeight;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = MapCanvasPainter.mapBackground,
    );
    // Bound miniature sampling work independently of map size and zoom.
    final step = (math.max(w, h) / 128).ceil().clamp(1, 256);
    final paint = Paint()..filterQuality = FilterQuality.low;
    if (values != null) {
      final batch =
          (fog == null || player == null) &&
          textures.isNotEmpty &&
          textures.length <= 128 &&
          w % step == 0 &&
          h % step == 0 &&
          w * h >= 1024;
      final batches = <int, _TileBatch>{};
      final extent = size.width * step / w;
      final aspect = (size.height * w) / (size.width * h);
      for (var y = 0; y < h; y += step) {
        for (var x = 0; x < w; x += step) {
          final value = values![y * w + x], texture = textures[value];
          if (batch && texture != null && texture.width == texture.height) {
            batches
                .putIfAbsent(value, () => _TileBatch(texture, aspect))
                .add(
                  canvas,
                  paint,
                  x * extent / step,
                  y * extent / step,
                  extent,
                );
            continue;
          }
          var end = x + step;
          // Fog is sampled per cell. Never merge across its boundaries.
          if (texture == null && (fog == null || player == null)) {
            while (end < w && values![y * w + end] == value) {
              end += step;
            }
          }
          final rect = Rect.fromLTRB(
            x / w * size.width,
            y / h * size.height,
            math.min(end, w) / w * size.width,
            math.min(y + step, h) / h * size.height,
          );
          if (texture != null) {
            canvas.drawImageRect(
              texture.image,
              Rect.fromLTWH(
                0,
                0,
                texture.width.toDouble(),
                texture.height.toDouble(),
              ),
              rect,
              paint,
            );
          } else {
            canvas.drawRect(
              rect,
              paint
                ..color = MapCanvasPainter._tilePalette[_paletteIndex(value)],
            );
          }
          if (fog?.length == w * h &&
              player != null &&
              player! >= 0 &&
              player! < 8 &&
              fog![y * w + x] & (1 << player!) != 0) {
            canvas.drawRect(rect, Paint()..color = const Color(0xAA090D15));
          }
          x = end - step;
        }
      }
      for (final group in batches.values) {
        group.flush(canvas, paint);
      }
    }
    final points = scene?.points;
    if (points != null && points.isNotEmpty) {
      final coordinates = Float32List(points.length * 2);
      var i = 0;
      for (final point in points) {
        coordinates[i++] = point.pixelX / (w * 32) * size.width;
        coordinates[i++] = point.pixelY / (h * 32) * size.height;
      }
      canvas.drawRawPoints(
        ui.PointMode.points,
        coordinates,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFF6C85F),
      );
    }
    final b = layout.visibleTiles;
    canvas.drawRect(
      Rect.fromLTRB(
        b.left / w * size.width,
        b.top / h * size.height,
        b.rightExclusive / w * size.width,
        b.bottomExclusive / h * size.height,
      ),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = MapCanvasPainter.mapBoundary
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MinimapPainter old) =>
      old.layout != layout ||
      old.values != values ||
      old.textures != textures ||
      old.scene != scene ||
      old.fog != fog ||
      old.player != player;
}

class MapCanvasPainter extends CustomPainter {
  MapCanvasPainter({
    required this.layout,
    required this.rawTileValues,
    this.analysisView,
    this.analysisMode = TerrainAnalysisMode.off,
    this.distanceMeasurement,
    this.rangeProjection,
    this.powerField,
    this.showLayoutPower = false,
    this.terrainTextures = const {},
    this.unsupportedRawValues = const [],
    this.objectTextures = const {},
    this.onPaintMeasured,
    this.fogValues,
    this.fogPlayer,
    this.selectedTile,
    this.rectanglePreview,
    this.placementGhost,
    this.placementGhostTile,
    this.placementGhostPixel,
    this.gridVisible = true,
    this.gridSpacingPixels,
    this.placementIsBlocked = false,
    this.layerScene,
    this.selectionRegionPreview,
    this.selectionMovePreview,
  }) : assert(
         rawTileValues == null ||
             rawTileValues.length == layout.mapWidth * layout.mapHeight,
       );

  static const viewportBackground = Color(0xFF0C1016);
  static const mapBackground = Color(0xFF17202A);
  static const mapBoundary = Color(0xFF70A1FF);
  static const minorGrid = Color(0x263E536F);
  static const majorGrid = Color(0x665E789D);
  static const unsupportedTileBackground = Color(0xFF42162F);
  static const unsupportedTileMark = Color(0xFFFF6BAA);

  static const _tilePalette = <Color>[
    Color(0xFF27384A),
    Color(0xFF334B43),
    Color(0xFF4C4433),
    Color(0xFF4B3544),
    Color(0xFF2E4554),
    Color(0xFF3F5037),
    Color(0xFF55452F),
    Color(0xFF493B57),
    Color(0xFF30475E),
    Color(0xFF3B594C),
    Color(0xFF5C5038),
    Color(0xFF593F4F),
    Color(0xFF375365),
    Color(0xFF486040),
    Color(0xFF68543A),
    Color(0xFF564566),
  ];

  final MapCanvasLayout layout;
  final UnitRangeProjection? rangeProjection;
  final UnitPowerField? powerField;
  final bool showLayoutPower;
  final TerrainAnalysisView? analysisView;
  final TerrainAnalysisMode analysisMode;
  final MapDistanceMeasurement? distanceMeasurement;
  final List<int>? rawTileValues;
  final List<int>? fogValues;
  final int? fogPlayer;
  final Map<int, TerrainTileTexture> terrainTextures;
  final List<int> unsupportedRawValues;
  final Map<StarCraftObjectGraphicKey, ObjectSpriteTexture> objectTextures;
  final MapCanvasPaintObserver? onPaintMeasured;
  final TerrainTileCoordinate? selectedTile;
  final TerrainTileRegion? rectanglePreview;
  final MapCanvasPlacementGhost? placementGhost;
  final TerrainTileCoordinate? placementGhostTile;
  final ({int x, int y})? placementGhostPixel;
  final bool gridVisible;
  final int? gridSpacingPixels;
  final bool placementIsBlocked;
  final MapLayerScene? layerScene;
  final MapLayerPixelRegion? selectionRegionPreview;
  final MapCanvasMoveRequest? selectionMovePreview;

  @override
  void paint(Canvas canvas, Size size) {
    final observer = onPaintMeasured;
    final stopwatch = observer == null ? null : (Stopwatch()..start());
    final counters = observer == null ? null : _MapCanvasPaintCounters();
    var analysisCounts = (0, 0);
    developer.Timeline.startSync(
      'MapCanvasPainter.paint',
      arguments: {
        'mapWidth': layout.mapWidth,
        'mapHeight': layout.mapHeight,
        'visibleTileCount': layout.visibleTiles.tileCount,
        'zoom': layout.zoom,
        'gridStep': layout.gridStep,
        'hasTerrain': rawTileValues != null,
        'textureCount': terrainTextures.length,
        'objectPointCount': layerScene?.points.length ?? 0,
        'availableObjectTextureCount': objectTextures.length,
      },
    );
    try {
      canvas.drawRect(Offset.zero & size, Paint()..color = viewportBackground);
      canvas.save();
      canvas.clipRect(Offset.zero & size);

      final mapRect = layout.mapRect;
      canvas.drawRect(mapRect, Paint()..color = mapBackground);
      _paintTerrain(canvas, counters);
      analysisCounts = _paintAnalysis(canvas);
      _paintPowerField(canvas);
      _paintGrid(canvas);
      _paintObjectLayers(canvas, counters);
      _paintRanges(canvas);
      _paintFog(canvas);
      _paintEditOverlay(canvas);
      canvas.drawRect(
        mapRect,
        Paint()
          ..color = mapBoundary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      canvas.restore();
    } finally {
      developer.Timeline.finishSync();
      if (observer != null && stopwatch != null && counters != null) {
        stopwatch.stop();
        observer(
          MapCanvasPaintMetrics(
            paintDuration: stopwatch.elapsed,
            mapWidth: layout.mapWidth,
            mapHeight: layout.mapHeight,
            zoom: layout.zoom,
            gridStep: layout.gridStep,
            visibleTiles: layout.visibleTiles,
            textureTileCount: counters.textureTileCount,
            fallbackTileCount: counters.fallbackTileCount,
            fallbackDrawCount: counters.fallbackDrawCount,
            unsupportedTileCount: counters.unsupportedTileCount,
            objectTextureCount: counters.objectTextureCount,
            objectMarkerCount: counters.objectMarkerCount,
            culledObjectCount: counters.culledObjectCount,
            analysisTileCount: analysisCounts.$1,
            analysisMiniTileCount: analysisCounts.$2,
          ),
        );
      }
    }
  }

  void _paintRanges(Canvas canvas) {
    final rings = rangeProjection?.rings;
    if (rings == null || rings.isEmpty) return;
    final scale = layout.tileExtent / 32;
    canvas.save();
    canvas.clipRect(layout.mapRect);
    for (final ring in rings) {
      final center =
          layout.mapRect.topLeft + Offset(ring.x * scale, ring.y * scale);
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = switch (ring.kind) {
          UnitRangeKind.sight => const Color(0xFFF8D76A),
          UnitRangeKind.ground => const Color(0xFFEF6470),
          UnitRangeKind.air => const Color(0xFF58CFE8),
        };
      if (!(Rect.fromCircle(
        center: center,
        radius: ring.maximum * scale,
      ).overlaps(Offset.zero & layout.viewportSize))) {
        continue;
      }
      canvas.drawCircle(center, ring.maximum * scale, paint);
      if (ring.minimum > 0) {
        paint.strokeWidth = 1;
        canvas.drawCircle(center, ring.minimum * scale, paint);
      }
    }
    canvas.restore();
  }

  void _paintPowerField(Canvas canvas) {
    if (!showLayoutPower) return;
    canvas.save();
    canvas.clipRect(layout.mapRect);
    final field = powerField;
    if (field == null || field.failure != null) {
      canvas.drawRect(layout.mapRect, Paint()..color = const Color(0x667D8796));
    } else {
      canvas.drawRect(layout.mapRect, Paint()..color = const Color(0x33EF6470));
      final scale = layout.tileExtent / 32, path = Path();
      for (final provider in field.providers) {
        for (final strip in UnitPsiField.strips) {
          final rect = Rect.fromLTRB(
            layout.mapRect.left + (provider.x + strip.left) * scale,
            layout.mapRect.top + (provider.y + strip.top) * scale,
            layout.mapRect.left + (provider.x + strip.right) * scale,
            layout.mapRect.top + (provider.y + strip.bottom) * scale,
          );
          if (rect.overlaps(Offset.zero & layout.viewportSize)) {
            path.addRect(rect);
          }
        }
      }
      canvas.drawPath(path, Paint()..color = const Color(0x9944B888));
    }
    canvas.restore();
  }

  (int, int) _paintAnalysis(Canvas canvas) {
    if (analysisMode == TerrainAnalysisMode.off) return (0, 0);
    if (analysisMode == TerrainAnalysisMode.distance) {
      final measure = distanceMeasurement;
      if (measure == null) return (0, 0);
      final scale = layout.tileExtent / 32;
      final center =
          layout.mapRect.topLeft + Offset(measure.x * scale, measure.y * scale);
      canvas.save();
      canvas.clipRect(layout.mapRect);
      final paint = Paint()
        ..color = const Color(0xFFF8D76A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(center, measure.radius * scale, paint);
      canvas.drawLine(
        center - const Offset(5, 0),
        center + const Offset(5, 0),
        paint,
      );
      canvas.drawLine(
        center - const Offset(0, 5),
        center + const Offset(0, 5),
        paint,
      );
      canvas.restore();
      return (0, 0);
    }
    final view = analysisView;
    if (view == null ||
        view.width != layout.mapWidth ||
        view.height != layout.mapHeight) {
      return (0, 0);
    }
    final paints = [
      for (final color in [
        0x9944B888,
        0x996587E8,
        0x99EF6470,
        0x99E8BD55,
        0x997D8796,
      ])
        Paint()..color = Color(color),
    ];
    final visible = layout.visibleTiles;
    var count = 0, minis = 0;
    final exact = layout.tileExtent >= 8;
    for (var y = visible.top; y < visible.bottomExclusive; y++) {
      for (var x = visible.left; x < visible.rightExclusive; x++) {
        count++;
        final facts =
            analysisMode == TerrainAnalysisMode.power ||
                analysisMode == TerrainAnalysisMode.creep
            ? null
            : view.tileAt(x, y);
        final rect = _tileRect(x, y);
        final unknown =
            facts == null ||
            (analysisMode == TerrainAnalysisMode.elevation &&
                facts.midMask == null);
        if (unknown) {
          canvas.drawRect(rect, paints[4]);
          if (layout.tileExtent >= 8) {
            canvas.drawLine(
              rect.topLeft,
              rect.bottomRight,
              Paint()
                ..color = const Color(0xFFC7CED7)
                ..strokeWidth = 1,
            );
          }
          continue;
        }
        if (analysisMode == TerrainAnalysisMode.buildable) {
          canvas.drawRect(rect, paints[facts.buildable ? 0 : 2]);
        } else if (exact) {
          final extent = layout.tileExtent / 4;
          for (var mini = 0; mini < 16; mini++) {
            final index = analysisMode == TerrainAnalysisMode.elevation
                ? facts.elevation(mini)!
                : (facts.walkableMask & (1 << mini)) != 0
                ? 0
                : 2;
            canvas.drawRect(
              Rect.fromLTWH(
                rect.left + (mini % 4) * extent,
                rect.top + (mini ~/ 4) * extent,
                extent,
                extent,
              ),
              paints[index],
            );
            minis++;
          }
        } else {
          // At low zoom mixed tiles are explicit, never one sampled mini-tile.
          final index = analysisMode == TerrainAnalysisMode.walkable
              ? facts.walkableMask == 65535
                    ? 0
                    : facts.walkableMask == 0
                    ? 2
                    : 3
              : facts.highMask == 65535
              ? 2
              : facts.highMask != 0
              ? 3
              : facts.midMask == 65535
              ? 1
              : facts.midMask == 0
              ? 0
              : 3;
          canvas.drawRect(rect, paints[index]);
        }
      }
    }
    return (count, minis);
  }

  void _paintFog(Canvas canvas) {
    final values = fogValues, player = fogPlayer;
    if (values == null ||
        player == null ||
        player < 0 ||
        player > 7 ||
        values.length != layout.mapWidth * layout.mapHeight) {
      return;
    }
    final bounds = layout.visibleTiles,
        paint = Paint()..color = const Color(0xAA090D15);
    for (var y = bounds.top; y < bounds.bottomExclusive; y++) {
      for (var x = bounds.left; x < bounds.rightExclusive; x++) {
        if (values[y * layout.mapWidth + x] & (1 << player) != 0) {
          canvas.drawRect(
            Rect.fromLTWH(
              layout.mapRect.left + x * layout.tileExtent,
              layout.mapRect.top + y * layout.tileExtent,
              layout.tileExtent,
              layout.tileExtent,
            ),
            paint,
          );
        }
      }
    }
  }

  void _paintTerrain(Canvas canvas, _MapCanvasPaintCounters? counters) {
    final values = rawTileValues;
    final bounds = layout.visibleTiles;
    if (values == null || bounds.isEmpty) {
      return;
    }

    final fallbackPaint = Paint();
    final imagePaint = Paint()..filterQuality = FilterQuality.none;
    final unsupported = unsupportedRawValues.toSet();
    final batch = bounds.tileCount >= 1024 && terrainTextures.length <= 128;
    final batches = <int, _TileBatch>{};
    for (var y = bounds.top; y < bounds.bottomExclusive; y++) {
      for (var x = bounds.left; x < bounds.rightExclusive; x++) {
        final rawValue = values[y * layout.mapWidth + x];
        final tileRect = Rect.fromLTWH(
          layout.mapRect.left + x * layout.tileExtent,
          layout.mapRect.top + y * layout.tileExtent,
          layout.tileExtent,
          layout.tileExtent,
        );
        final texture = terrainTextures[rawValue];
        if (texture != null) {
          counters?.textureTileCount++;
          if (batch && texture.width == texture.height) {
            batches
                .putIfAbsent(rawValue, () => _TileBatch(texture))
                .add(
                  canvas,
                  imagePaint,
                  tileRect.left,
                  tileRect.top,
                  layout.tileExtent,
                );
            continue;
          }
          canvas.drawImageRect(
            texture.image,
            Rect.fromLTWH(
              0,
              0,
              texture.width.toDouble(),
              texture.height.toDouble(),
            ),
            tileRect,
            imagePaint,
          );
        } else if (!unsupported.contains(rawValue)) {
          final start = x;
          while (x + 1 < bounds.rightExclusive &&
              values[y * layout.mapWidth + x + 1] == rawValue) {
            x++;
          }
          final count = x - start + 1;
          if (counters != null) {
            counters.fallbackTileCount += count;
            counters.fallbackDrawCount++;
          }
          fallbackPaint.color = _tilePalette[_paletteIndex(rawValue)];
          canvas.drawRect(
            Rect.fromLTWH(
              tileRect.left,
              tileRect.top,
              count * layout.tileExtent,
              tileRect.height,
            ),
            fallbackPaint,
          );
        } else {
          counters?.unsupportedTileCount++;
          _paintUnsupportedTile(canvas, tileRect);
        }
      }
    }
    for (final group in batches.values) {
      group.flush(canvas, imagePaint);
    }
  }

  void _paintUnsupportedTile(Canvas canvas, Rect tileRect) {
    canvas.drawRect(tileRect, Paint()..color = unsupportedTileBackground);
    if (layout.tileExtent < 6) {
      return;
    }

    final markPaint = Paint()
      ..color = unsupportedTileMark
      ..strokeWidth = math.min(2, math.max(1, layout.tileExtent / 12));
    canvas.drawLine(tileRect.topLeft, tileRect.bottomRight, markPaint);
    canvas.drawLine(tileRect.topRight, tileRect.bottomLeft, markPaint);
  }

  void _paintGrid(Canvas canvas) {
    final bounds = layout.visibleTiles;
    if (!gridVisible || bounds.isEmpty) {
      return;
    }

    var step = math.max(1, gridSpacingPixels ?? layout.gridStep * 32);
    final scale = layout.tileExtent / 32;
    // Thin dense grids at low zoom without changing the map-origin lattice.
    while (step * scale < 8) {
      step *= 2;
    }
    final mapRect = layout.mapRect;
    final gridPaint = Paint()
      ..color = step <= 32 ? minorGrid : majorGrid
      ..strokeWidth = 1;
    final firstColumn = _firstMultipleAtOrAfter(bounds.left * 32, step);
    final firstRow = _firstMultipleAtOrAfter(bounds.top * 32, step);

    for (var x = firstColumn; x <= bounds.rightExclusive * 32; x += step) {
      final pixelX = mapRect.left + x * scale;
      canvas.drawLine(
        Offset(pixelX, mapRect.top),
        Offset(pixelX, mapRect.bottom),
        gridPaint,
      );
    }
    for (var y = firstRow; y <= bounds.bottomExclusive * 32; y += step) {
      final pixelY = mapRect.top + y * scale;
      canvas.drawLine(
        Offset(mapRect.left, pixelY),
        Offset(mapRect.right, pixelY),
        gridPaint,
      );
    }
  }

  void _paintObjectLayers(Canvas canvas, _MapCanvasPaintCounters? counters) {
    final scene = layerScene;
    if (scene == null) {
      return;
    }

    for (final region in scene.regions) {
      final selected = scene.selectedObjects.contains(region.object);
      final move = selected ? selectionMovePreview : null;
      final rect = _mapPixelRegionRect(
        region,
        dx: move?.dx ?? 0,
        dy: move?.dy ?? 0,
      );
      if (!rect.overlaps(Offset.zero & layout.viewportSize)) {
        continue;
      }
      canvas.drawRect(
        rect,
        Paint()
          ..color = selected
              ? const Color(0x335FE3C0)
              : const Color(0x1F5FE3C0),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..color = selected ? const Color(0xFFF6C85F) : const Color(0xFF5FE3C0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 3 : 1.5,
      );
    }

    for (final layer in const [
      MapLayerType.doodads,
      MapLayerType.sprites,
      MapLayerType.units,
    ]) {
      for (final point in scene.points.where(
        (candidate) => candidate.object.layer == layer,
      )) {
        final selected = scene.selectedObjects.contains(point.object);
        // DD2 records describe editor metadata for doodad terrain that is
        // already visible through MTXM. Painting the generic missing-texture
        // marker for every record covers that terrain with orange squares.
        if (layer == MapLayerType.doodads && !selected) {
          continue;
        }
        final move = selected ? selectionMovePreview : null;
        final center = _mapPixelOffset(
          point.pixelX + (move?.dx ?? 0),
          point.pixelY + (move?.dy ?? 0),
        );
        _paintPointObject(
          canvas,
          point,
          center,
          selected: selected,
          counters: counters,
        );
      }
    }
  }

  void _paintPointObject(
    Canvas canvas,
    MapLayerPointObject point,
    Offset center, {
    required bool selected,
    required _MapCanvasPaintCounters? counters,
  }) {
    final texture = point.graphicKey == null
        ? null
        : objectTextures[point.graphicKey];
    if (texture != null) {
      if (_paintObjectTexture(canvas, texture, center, selected: selected)) {
        counters?.objectTextureCount++;
        if (point.ownerArgb != null) {
          canvas.drawCircle(
            center + const Offset(7, 7),
            3,
            Paint()..color = Color(point.ownerArgb!),
          );
        }
      } else {
        counters?.culledObjectCount++;
      }
      return;
    }
    if (!(Offset.zero & layout.viewportSize).inflate(12).contains(center)) {
      counters?.culledObjectCount++;
      return;
    }
    counters?.objectMarkerCount++;
    final radius = (layout.tileExtent * 0.32).clamp(3.5, 9.0).toDouble();
    final fill = Paint()
      ..color = point.ownerArgb != null
          ? Color(point.ownerArgb!)
          : switch (point.object.layer) {
              MapLayerType.units => const Color(0xFF70A1FF),
              MapLayerType.sprites => const Color(0xFFFF8BCB),
              MapLayerType.doodads => const Color(0xFFFFB454),
              _ => const Color(0xFFD2D9E6),
            };
    final outline = Paint()
      ..color = selected ? const Color(0xFFF6C85F) : const Color(0xFFE8EDF6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 3 : 1.5;

    switch (point.object.layer) {
      case MapLayerType.units:
        canvas.drawCircle(center, radius, fill);
        canvas.drawCircle(center, radius, outline);
        canvas.drawLine(
          center - Offset(radius * 0.55, 0),
          center + Offset(radius * 0.55, 0),
          outline,
        );
        canvas.drawLine(
          center - Offset(0, radius * 0.55),
          center + Offset(0, radius * 0.55),
          outline,
        );
      case MapLayerType.sprites:
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius, center.dy)
          ..lineTo(center.dx, center.dy + radius)
          ..lineTo(center.dx - radius, center.dy)
          ..close();
        canvas.drawPath(path, fill);
        canvas.drawPath(path, outline);
      case MapLayerType.doodads:
        final rect = Rect.fromCenter(
          center: center,
          width: radius * 1.8,
          height: radius * 1.8,
        );
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, outline);
      case MapLayerType.terrain:
      case MapLayerType.locations:
        break;
    }
  }

  bool _paintObjectTexture(
    Canvas canvas,
    ObjectSpriteTexture texture,
    Offset center, {
    required bool selected,
  }) {
    final scale = layout.tileExtent / 32;
    final destination = Rect.fromLTWH(
      center.dx - texture.anchorX * scale,
      center.dy - texture.anchorY * scale,
      texture.width * scale,
      texture.height * scale,
    );
    if (!destination.overlaps(Offset.zero & layout.viewportSize)) {
      return false;
    }
    canvas.drawImageRect(
      texture.image,
      Rect.fromLTWH(0, 0, texture.width.toDouble(), texture.height.toDouble()),
      destination,
      Paint()..filterQuality = FilterQuality.none,
    );
    if (selected) {
      canvas.drawRect(
        destination,
        Paint()
          ..color = const Color(0xFFF6C85F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    return true;
  }

  Offset _mapPixelOffset(int pixelX, int pixelY) => Offset(
    layout.mapRect.left + pixelX / 32 * layout.tileExtent,
    layout.mapRect.top + pixelY / 32 * layout.tileExtent,
  );

  Rect _mapPixelRegionRect(
    MapLayerRegionObject region, {
    int dx = 0,
    int dy = 0,
  }) {
    final first = _mapPixelOffset(region.left + dx, region.top + dy);
    final second = _mapPixelOffset(region.right + dx, region.bottom + dy);
    return Rect.fromLTRB(
      math.min(first.dx, second.dx),
      math.min(first.dy, second.dy),
      math.max(first.dx, second.dx),
      math.max(first.dy, second.dy),
    );
  }

  void _paintEditOverlay(Canvas canvas) {
    final selectionRegion = selectionRegionPreview;
    if (selectionRegion != null) {
      final rect = Rect.fromPoints(
        _mapPixelOffset(selectionRegion.left, selectionRegion.top),
        _mapPixelOffset(selectionRegion.right, selectionRegion.bottom),
      );
      canvas.drawRect(rect, Paint()..color = const Color(0x2670A1FF));
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFF8DB4FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
    final selected = selectedTile;
    if (selected != null &&
        selected.x >= 0 &&
        selected.x < layout.mapWidth &&
        selected.y >= 0 &&
        selected.y < layout.mapHeight) {
      canvas.drawRect(
        _tileRect(selected.x, selected.y),
        Paint()
          ..color = const Color(0xFFF6C85F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    final region = rectanglePreview;
    if (region != null) {
      final rect = Rect.fromLTRB(
        layout.mapRect.left + region.left * layout.tileExtent,
        layout.mapRect.top + region.top * layout.tileExtent,
        layout.mapRect.left + (region.right + 1) * layout.tileExtent,
        layout.mapRect.top + (region.bottom + 1) * layout.tileExtent,
      );
      canvas.drawRect(rect, Paint()..color = const Color(0x3370A1FF));
      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFF9EBEFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    _paintPlacementGhost(canvas);
  }

  /// Doodads cover tiles; point objects show a cursor around the stored center.
  void _paintPlacementGhost(Canvas canvas) {
    final ghost = placementGhost;
    final tile = placementGhostTile;
    if (ghost == null || tile == null) {
      return;
    }
    final originX = ghost.originX(tile.x);
    final originY = ghost.originY(tile.y);
    final point = placementGhostPixel;
    final rect = point == null
        ? Rect.fromLTWH(
            layout.mapRect.left + originX * layout.tileExtent,
            layout.mapRect.top + originY * layout.tileExtent,
            ghost.tileWidth * layout.tileExtent,
            ghost.tileHeight * layout.tileExtent,
          )
        : Rect.fromCenter(
            center: Offset(
              layout.mapRect.left + point.x * layout.tileExtent / 32,
              layout.mapRect.top + point.y * layout.tileExtent / 32,
            ),
            width: layout.tileExtent * ghost.pointWidthPixels / 32,
            height: layout.tileExtent * ghost.pointHeightPixels / 32,
          );
    final fitsMap = point != null
        ? point.x >= 0 &&
              point.y >= 0 &&
              point.x < layout.mapWidth * 32 &&
              point.y < layout.mapHeight * 32
        : originX >= 0 &&
              originY >= 0 &&
              originX + ghost.tileWidth <= layout.mapWidth &&
              originY + ghost.tileHeight <= layout.mapHeight;
    final canPlace = fitsMap && !placementIsBlocked;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..color = canPlace
              ? const Color(0x3358E08A)
              : const Color(0x33F26D6D),
      )
      ..drawRect(
        rect,
        Paint()
          ..color = canPlace ? const Color(0xFF7BE3A6) : const Color(0xFFF48A8A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    if (point != null) {
      final paint = Paint()
        ..color = canPlace ? const Color(0xFF7BE3A6) : const Color(0xFFF48A8A)
        ..strokeWidth = 1;
      canvas.drawLine(
        rect.center - const Offset(4, 0),
        rect.center + const Offset(4, 0),
        paint,
      );
      canvas.drawLine(
        rect.center - const Offset(0, 4),
        rect.center + const Offset(0, 4),
        paint,
      );
    }
  }

  Rect _tileRect(int x, int y) => Rect.fromLTWH(
    layout.mapRect.left + x * layout.tileExtent,
    layout.mapRect.top + y * layout.tileExtent,
    layout.tileExtent,
    layout.tileExtent,
  );

  @override
  bool shouldRepaint(covariant MapCanvasPainter oldDelegate) {
    return !identical(oldDelegate.analysisView, analysisView) ||
        !identical(oldDelegate.rangeProjection, rangeProjection) ||
        !identical(oldDelegate.powerField, powerField) ||
        oldDelegate.showLayoutPower != showLayoutPower ||
        oldDelegate.analysisMode != analysisMode ||
        oldDelegate.distanceMeasurement != distanceMeasurement ||
        oldDelegate.layout.viewportSize != layout.viewportSize ||
        oldDelegate.layout.mapWidth != layout.mapWidth ||
        oldDelegate.layout.mapHeight != layout.mapHeight ||
        oldDelegate.layout.mapRect != layout.mapRect ||
        oldDelegate.layout.tileExtent != layout.tileExtent ||
        oldDelegate.layout.gridStep != layout.gridStep ||
        oldDelegate.gridVisible != gridVisible ||
        oldDelegate.gridSpacingPixels != gridSpacingPixels ||
        oldDelegate.placementGhostPixel != placementGhostPixel ||
        !identical(oldDelegate.rawTileValues, rawTileValues) ||
        !identical(oldDelegate.fogValues, fogValues) ||
        oldDelegate.fogPlayer != fogPlayer ||
        !identical(oldDelegate.terrainTextures, terrainTextures) ||
        !identical(oldDelegate.unsupportedRawValues, unsupportedRawValues) ||
        !identical(oldDelegate.objectTextures, objectTextures) ||
        oldDelegate.onPaintMeasured != onPaintMeasured ||
        oldDelegate.selectedTile != selectedTile ||
        oldDelegate.placementGhost?.tileWidth != placementGhost?.tileWidth ||
        oldDelegate.placementGhost?.tileHeight != placementGhost?.tileHeight ||
        oldDelegate.placementGhostTile != placementGhostTile ||
        oldDelegate.placementIsBlocked != placementIsBlocked ||
        oldDelegate.rectanglePreview?.left != rectanglePreview?.left ||
        oldDelegate.rectanglePreview?.top != rectanglePreview?.top ||
        oldDelegate.rectanglePreview?.right != rectanglePreview?.right ||
        oldDelegate.rectanglePreview?.bottom != rectanglePreview?.bottom ||
        !identical(oldDelegate.layerScene, layerScene) ||
        oldDelegate.selectionRegionPreview != selectionRegionPreview ||
        oldDelegate.selectionMovePreview != selectionMovePreview;
  }
}

final class _MapCanvasPaintCounters {
  int textureTileCount = 0;
  int fallbackTileCount = 0;
  int fallbackDrawCount = 0;
  int unsupportedTileCount = 0;
  int objectTextureCount = 0;
  int objectMarkerCount = 0;
  int culledObjectCount = 0;
}

class _CanvasBadge extends StatelessWidget {
  const _CanvasBadge({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE6171C24),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF344056)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: const Color(0xFF9EBEFF)),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFD2D9E6),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CanvasZoomControls extends StatelessWidget {
  const _CanvasZoomControls({
    required this.zoom,
    required this.canZoomOut,
    required this.canZoomIn,
    required this.onZoomOut,
    required this.onFit,
    required this.onZoomIn,
  });

  final double zoom;
  final bool canZoomOut;
  final bool canZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;
  final VoidCallback onZoomIn;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xE6171C24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: const BorderSide(color: Color(0xFF344056)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ZoomButton(
            key: const Key('map-canvas-zoom-out'),
            tooltip: 'Zoom out',
            icon: Icons.remove_rounded,
            onPressed: canZoomOut ? onZoomOut : null,
          ),
          Tooltip(
            message: 'Fit map to view',
            child: InkWell(
              key: const Key('map-canvas-fit'),
              onTap: onFit,
              child: SizedBox(
                width: 54,
                height: 28,
                child: Center(
                  child: Text(
                    '${(zoom * 100).round()}%',
                    key: const Key('map-canvas-zoom-level'),
                    style: const TextStyle(
                      color: Color(0xFFD2D9E6),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _ZoomButton(
            key: const Key('map-canvas-zoom-in'),
            tooltip: 'Zoom in',
            icon: Icons.add_rounded,
            onPressed: canZoomIn ? onZoomIn : null,
          ),
        ],
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 15,
      color: const Color(0xFF9EBEFF),
      disabledColor: const Color(0xFF536076),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      visualDensity: VisualDensity.compact,
    );
  }
}

MapCanvasVisibleTiles _visibleTileBounds({
  required Rect visibleRect,
  required Rect mapRect,
  required double tileExtent,
  required int mapWidth,
  required int mapHeight,
}) {
  if (visibleRect.isEmpty) {
    return const MapCanvasVisibleTiles(
      left: 0,
      top: 0,
      rightExclusive: 0,
      bottomExclusive: 0,
    );
  }

  final left = ((visibleRect.left - mapRect.left) / tileExtent)
      .floor()
      .clamp(0, mapWidth)
      .toInt();
  final top = ((visibleRect.top - mapRect.top) / tileExtent)
      .floor()
      .clamp(0, mapHeight)
      .toInt();
  final right = ((visibleRect.right - mapRect.left) / tileExtent)
      .ceil()
      .clamp(0, mapWidth)
      .toInt();
  final bottom = ((visibleRect.bottom - mapRect.top) / tileExtent)
      .ceil()
      .clamp(0, mapHeight)
      .toInt();

  return MapCanvasVisibleTiles(
    left: left,
    top: top,
    rightExclusive: right,
    bottomExclusive: bottom,
  );
}

Offset _constrainPanOffset({
  required Offset requestedPan,
  required Rect centeredMapRect,
  required Size viewportSize,
  required double contentPadding,
}) {
  double constrainAxis({
    required double requested,
    required double mapStart,
    required double mapEnd,
    required double mapExtent,
    required double viewportExtent,
  }) {
    final edgePadding = math.min(contentPadding, viewportExtent / 2);
    final availableExtent = math.max(0, viewportExtent - edgePadding * 2);
    if (mapExtent <= availableExtent) {
      return 0;
    }

    final minimum = edgePadding - mapEnd;
    final maximum = viewportExtent - edgePadding - mapStart;
    return requested.clamp(minimum, maximum).toDouble();
  }

  return Offset(
    constrainAxis(
      requested: requestedPan.dx,
      mapStart: centeredMapRect.left,
      mapEnd: centeredMapRect.right,
      mapExtent: centeredMapRect.width,
      viewportExtent: viewportSize.width,
    ),
    constrainAxis(
      requested: requestedPan.dy,
      mapStart: centeredMapRect.top,
      mapEnd: centeredMapRect.bottom,
      mapExtent: centeredMapRect.height,
      viewportExtent: viewportSize.height,
    ),
  );
}

int _gridStepFor({required double tileExtent, required int maximumDimension}) {
  var step = 1;
  while (tileExtent * step < 8 && step < maximumDimension) {
    step *= 2;
  }
  return step;
}

int _firstMultipleAtOrAfter(int value, int step) {
  return ((value + step - 1) ~/ step) * step;
}

int _paletteIndex(int rawValue) {
  return (rawValue ^ (rawValue >> 4) ^ (rawValue >> 8)) &
      (MapCanvasPainter._tilePalette.length - 1);
}

Iterable<TerrainTileCoordinate> _tileLine(
  TerrainTileCoordinate start,
  TerrainTileCoordinate end,
) sync* {
  var x = start.x;
  var y = start.y;
  final deltaX = (end.x - start.x).abs();
  final stepX = start.x < end.x ? 1 : -1;
  final deltaY = -(end.y - start.y).abs();
  final stepY = start.y < end.y ? 1 : -1;
  var error = deltaX + deltaY;

  while (true) {
    yield TerrainTileCoordinate(x: x, y: y);
    if (x == end.x && y == end.y) {
      return;
    }
    final doubledError = error * 2;
    if (doubledError >= deltaY) {
      error += deltaY;
      x += stepX;
    }
    if (doubledError <= deltaX) {
      error += deltaX;
      y += stepY;
    }
  }
}
