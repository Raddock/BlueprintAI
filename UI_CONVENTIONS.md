# Blueprint AI — UI Conventions

This document defines the visual language for Blueprint AI. Follow these conventions to ensure consistent implementation.

## Color Palette

### Dark Theme (Default)

| Name | Hex | Usage |
|------|-----|-------|
| Background | `#F5F5F7` | Main content area (light mode reference) |
| Sidebar BG | `#2C2C2E` | Navigation sidebar |
| Sidebar Hover | `#3A3A3C` | Hovered nav items |
| Surface | `#FFFFFF` | Cards, panels |
| Border | `#D2D2D7` | Card borders, dividers |
| Border Light | `#E5E5EA` | Subtle separators |

### Semantic Colors

| Name | Hex | Usage |
|------|-----|-------|
| Primary / Accent | `#0A84FF` | Actions, links, active states |
| Success | `#34C759` | Complete, ready, positive |
| Warning | `#FF9500` | Draft, needs attention |
| Danger | `#FF3B30` | Errors, destructive actions |
| Purple | `#AF52DE` | Design phase, special states |

### Light Tints (Backgrounds)

| Name | Hex | Usage |
|------|-----|-------|
| Accent Light | `#E8F4FF` | Selected states, hover |
| Success Light | `#E8F9ED` | Success badges |
| Warning Light | `#FFF5E6` | Warning badges |
| Purple Light | `#F5E6FB` | Design badges |

### Chat Panel (Dark)

| Name | Hex | Usage |
|------|-----|-------|
| Chat BG | `#1C1C1E` | Chat panel background |
| Chat Surface | `#2C2C2E` | Message bubbles, inputs |
| Chat Border | `#3A3A3C` | Borders in chat |

---

## Typography

Use system fonts for native Mac feel:

```swift
// SwiftUI
.font(.system(size: 24, weight: .semibold))  // Display
.font(.system(size: 16, weight: .semibold))  // Title
.font(.system(size: 14, weight: .regular))   // Body
.font(.system(size: 12, weight: .regular))   // Caption
.font(.system(size: 12, design: .monospaced)) // Code
```

| Style | Size | Weight | Usage |
|-------|------|--------|-------|
| Display | 24px | Semibold | Page titles |
| Title | 16px | Semibold | Section headers, card titles |
| Body | 14px | Regular | Main content, descriptions |
| Caption | 12px | Regular | Secondary info, timestamps |
| Code | 12px | Mono | File names, IDs, code |

### Letter Spacing
- Display: -0.5px
- Title: -0.3px
- Body/Caption: 0

---

## Spacing

Base unit: **4px**

| Token | Value | Usage |
|-------|-------|-------|
| `space-1` | 4px | Tight gaps |
| `space-2` | 8px | Related elements |
| `space-3` | 12px | Card padding (small) |
| `space-4` | 16px | Standard padding |
| `space-5` | 20px | Section gaps |
| `space-6` | 24px | Large gaps |
| `space-8` | 32px | Major sections |

---

## Border Radius

| Token | Value | Usage |
|-------|-------|-------|
| `radius-sm` | 6px | Buttons, badges, inputs |
| `radius-md` | 10px | Cards, panels |
| `radius-lg` | 14px | Large containers, modals |

---

## Shadows

```swift
// SwiftUI
.shadow(color: .black.opacity(0.04), radius: 1, y: 1)  // sm
.shadow(color: .black.opacity(0.08), radius: 6, y: 4)  // md
.shadow(color: .black.opacity(0.12), radius: 12, y: 8) // lg
```

| Token | Usage |
|-------|-------|
| `shadow-sm` | Cards at rest |
| `shadow-md` | Cards on hover |
| `shadow-lg` | Modals, dropdowns |

---

## Components

### Buttons

**Primary Button**
```swift
Button("Action") { }
    .padding(.horizontal, 14)
    .padding(.vertical, 8)
    .background(Color(hex: "#0A84FF"))
    .foregroundColor(.white)
    .cornerRadius(6)
    .font(.system(size: 13, weight: .medium))
```

**Secondary Button**
```swift
Button("Action") { }
    .padding(.horizontal, 14)
    .padding(.vertical, 8)
    .background(Color(hex: "#FAFAFA"))
    .foregroundColor(.primary)
    .cornerRadius(6)
    .overlay(
        RoundedRectangle(cornerRadius: 6)
            .stroke(Color(hex: "#D2D2D7"), lineWidth: 1)
    )
```

### Status Badges

```swift
// Ready (green)
Text("Ready")
    .font(.system(size: 11, weight: .medium))
    .padding(.horizontal, 8)
    .padding(.vertical, 3)
    .background(Color(hex: "#E8F9ED"))
    .foregroundColor(Color(hex: "#34C759"))
    .cornerRadius(10)

// Draft (orange)
// Design (purple)
// Same pattern, different colors
```

### Cards

```swift
VStack {
    // Content
}
.padding(16)
.background(.white)
.cornerRadius(14)
.overlay(
    RoundedRectangle(cornerRadius: 14)
        .stroke(Color(hex: "#E5E5EA"), lineWidth: 1)
)
.shadow(color: .black.opacity(0.04), radius: 1, y: 1)
```

### Input Fields

```swift
TextField("Placeholder...", text: $value)
    .textFieldStyle(.plain)
    .padding(12)
    .background(Color(hex: "#FAFAFA"))
    .cornerRadius(6)
    .overlay(
        RoundedRectangle(cornerRadius: 6)
            .stroke(Color(hex: "#D2D2D7"), lineWidth: 1)
    )
```

---

## Layout Patterns

### Sidebar + Content

```
┌────────────────────────────────────────────────┐
│ Sidebar (220px)  │  Content (flex)  │  Chat    │
│ Dark background  │  Light bg        │  (420px) │
│                  │                  │  Dark bg │
└────────────────────────────────────────────────┘
```

### Content Header

```
┌────────────────────────────────────────────────┐
│ Page Title                    [Action Buttons] │
│ Subtitle / description                         │
├────────────────────────────────────────────────┤
│ Content body with padding                      │
└────────────────────────────────────────────────┘
```

### Card Grid

```swift
LazyVGrid(columns: [
    GridItem(.flexible()),
    GridItem(.flexible())
], spacing: 16) {
    ForEach(items) { item in
        CardView(item: item)
    }
}
```

---

## Icons

Use **SF Symbols** throughout:

| Context | Symbol |
|---------|--------|
| Dashboard | `square.grid.2x2` |
| Features | `diamond` |
| Research | `circle.circle` |
| Design | `circle.lefthalf.filled` |
| Stories | `list.bullet.rectangle` |
| Export | `arrow.up.right` |
| Add | `plus` |
| Edit | `pencil` |
| Delete | `trash` |
| Checkmark | `checkmark` |
| Warning | `exclamationmark.triangle` |

---

## Animation

### Hover States
- Duration: 150ms
- Easing: ease-out

### View Transitions
- Duration: 200ms
- Easing: ease-out
- Use opacity + translateY for entry

### Card Hover
```swift
.scaleEffect(isHovered ? 1.02 : 1.0)
.shadow(... isHovered ? shadow-md : shadow-sm)
.animation(.easeOut(duration: 0.15), value: isHovered)
```

---

## Accessibility

- Minimum touch target: 44x44 points
- Color contrast: 4.5:1 minimum for text
- Support Dynamic Type
- All interactive elements keyboard accessible
- Use semantic labels for SF Symbols

---

## Do / Don't

✅ **Do:**
- Use consistent spacing from the scale
- Match the component patterns exactly
- Keep text concise in UI
- Use badges for status, not inline text

❌ **Don't:**
- Mix light and dark themes arbitrarily
- Use custom colors outside the palette
- Add decorative elements that don't serve function
- Use more than 2 font weights per view
