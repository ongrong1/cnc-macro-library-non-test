# 🔧 CNC MACRO LIBRARY

A comprehensive collection of CNC macro programs for Mitsubishi, Fanuc, and Okuma controllers.

**Author:** VO HOANG LONG - Sanyuu Seiki Co., Ltd.  
**Date:** 2026-01-18  
**License:** MIT  

---

## 📋 AVAILABLE MACROS

### 🔲 POCKET MILLING

| Macro | File | Description |
|-------|------|-------------|
| Rectangular Pocket | `pocket/rectangular_pocket_mitsubishi.nc` | Zigzag roughing + perimeter finish |
| Circular Pocket | `pocket/circular_pocket_mitsubishi.nc` | Spiral outward pattern |

### 🔩 THREAD MILLING

| Macro | File | Description |
|-------|------|-------------|
| Internal Thread | `thread-milling/internal_thread_mitsubishi.nc` | Helical internal threading |
| External Thread | `thread-milling/external_thread_mitsubishi.nc` | Helical external threading |

### 🕳️ DRILLING

| Macro | File | Description |
|-------|------|-------------|
| Bolt Circle | `drilling/bolt_circle_mitsubishi.nc` | Circular hole pattern |
| Grid Pattern | `drilling/grid_drilling_mitsubishi.nc` | Rectangular grid with zigzag optimization |

### ⬛ FACING

| Macro | File | Description |
|-------|------|-------------|
| Face Milling | `facing/face_milling_mitsubishi.nc` | Zigzag face milling |

### ⭕ BORING

| Macro | File | Description |
|-------|------|-------------|
| Helical Bore | `boring/helical_bore_mitsubishi.nc` | Helical ramping to enlarge holes |

### ➖ SLOT MILLING

| Macro | File | Description |
|-------|------|-------------|
| Slot (Nagaana) | `slot/slot_milling_mitsubishi.nc` | Slot with semicircular ends, rotatable |

### 📐 CHAMFER

| Macro | File | Description |
|-------|------|-------------|
| Hole Chamfer | `chamfer/chamfer_hole_mitsubishi.nc` | Chamfer holes with 90° or 60° tool |

---

## 📖 HOW TO USE

### Basic Call Format (G65)

```gcode
G65 P9100 X__ Y__ Z__ R__ ...parameters...
```

### Example: Rectangular Pocket

```gcode
(Pocket 100x60mm, depth 10mm, tool D20, stepdown 2mm)
G65 P9100 X0 Y0 Z-10. R2. W100. H60. D20. Q2. F200
```

### Example: Thread Milling M20x2.5

```gcode
(Internal M20x2.5, depth 15mm, right-hand thread)
G65 P9102 X0 Y0 Z-15. R2. A20. D16. K2.5 Q1 F100 M1
```

### Example: Bolt Circle 6 Holes

```gcode
(6 holes on R50 circle, starting at 0°, depth 15mm)
G65 P9104 X0 Y0 Z-15. R2. A50. B0 H6 Q3. F100
```

---

## 📝 PARAMETER REFERENCE

### Common Parameters

| Param | Letter | Description |
|-------|--------|-------------|
| X | #24 | X position / center |
| Y | #25 | Y position / center |
| Z | #26 | Z depth (negative) |
| R | #18 | R plane (clearance) |
| F | #9 | Feedrate |
| D | #7 | Tool diameter |
| Q | #17 | Step down / Peck depth |

### Pocket Parameters

| Param | Letter | Description |
|-------|--------|-------------|
| W | #23 | Width (X direction) |
| H | #11 | Height (Y direction) |
| A | #1 | Diameter (for circular) |

### Thread Parameters

| Param | Letter | Description |
|-------|--------|-------------|
| A | #1 | Thread major diameter |
| K | #6 | Pitch (mm) |
| M | #13 | Direction: 1=Right, 2=Left |

### Drilling Parameters

| Param | Letter | Description |
|-------|--------|-------------|
| A | #1 | Bolt circle radius |
| B | #2 | Start angle (degrees) |
| H | #11 | Number of holes |
| I | #4 | X spacing (grid) |
| J | #5 | Y spacing (grid) |
| U | #21 | Columns (grid) |
| V | #22 | Rows (grid) |

---

## ⚙️ CONTROLLER COMPATIBILITY

| Controller | Tested | Notes |
|------------|--------|-------|
| Mitsubishi M70 | ✅ | Primary target |
| Mitsubishi M80 | ✅ | Primary target |
| Mitsubishi M800 | ✅ | Primary target |
| Fanuc 0i | 🔄 | Coming soon |
| Fanuc 30i | 🔄 | Coming soon |
| Okuma OSP | 🔄 | Coming soon |

---

## 📁 DIRECTORY STRUCTURE

```
cnc-macro-library/
├── README.md
├── pocket/
│   ├── rectangular_pocket_mitsubishi.nc
│   └── circular_pocket_mitsubishi.nc
├── thread-milling/
│   ├── internal_thread_mitsubishi.nc
│   └── external_thread_mitsubishi.nc
├── drilling/
│   ├── bolt_circle_mitsubishi.nc
│   └── grid_drilling_mitsubishi.nc
├── facing/
│   └── face_milling_mitsubishi.nc
├── boring/
│   └── helical_bore_mitsubishi.nc
├── slot/
│   └── slot_milling_mitsubishi.nc
└── chamfer/
    └── chamfer_hole_mitsubishi.nc
```

---

## ⚠️ SAFETY WARNINGS

1. **ALWAYS test in simulation first** before running on actual machine
2. **Verify tool diameter** matches actual tool
3. **Check clearance plane (R)** is safe
4. **Start with reduced feedrate** for first test
5. **Keep hand on E-STOP** during first run

---

## 🔜 COMING SOON

- [ ] Fanuc versions of all macros
- [ ] Okuma versions
- [ ] Contour milling macro
- [ ] Engraving macro
- [ ] Probing macros
- [ ] Tool measurement macros

---

## 🤝 CONTRIBUTING

Feel free to:
- Report bugs
- Request new macros
- Submit pull requests
- Translate to other controllers

---

## 📄 LICENSE

MIT License - Free to use, modify, and distribute.

---

## 📧 CONTACT

**VO HOANG LONG**  
Sanyuu Seiki Co., Ltd.  
Gunma, Japan  

---

*Made with ❤️ for the CNC machining community*
