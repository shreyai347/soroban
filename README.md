# Soroban Abacus Calculator - Flutter PoC

A fully functional Proof of Concept (PoC) for replicating the functionality of a Japanese Soroban (Abacus) machine using Flutter. This app works on both Android and iOS platforms.

## Features

### 🧮 Core Abacus Functionality
- **Bi-quinary System**: Traditional 5-bead (heaven) + 4-bead (earth) system
- **Decimal Point Support**: Visual indicators and controls for decimal number representation
- **Interactive Beads**: Drag and tap gestures for manipulating beads
- **Configurable Rods**: Adjustable number of rods (default: 13)

### ➕ Mathematical Operations
- **Basic Operations**: Addition (+), Subtraction (−), Multiplication (×), Division (÷)
- **Real-time Calculation**: Immediate results with proper carrying logic
- **Operation History**: Track all calculations with clear visual feedback
- **Error Handling**: Division by zero protection and validation

### 🎨 User Interface
- **Beautiful Design**: Realistic wooden abacus appearance with gradients and shadows
- **Visual Feedback**: Animated bead movements with spring physics
- **Decimal Indicators**: Clear visual markers for decimal point positions
- **Responsive Layout**: Works on various screen sizes and orientations

### 📱 Cross-Platform Support
- **Android**: Full native support
- **iOS**: Full native support
- **Web**: Responsive web interface
- **Desktop**: Windows, macOS, and Linux support

## How to Use

### Setting Numbers
1. **Manual Input**: Drag beads up/down to set values
2. **Quick Examples**: Use preset buttons (123.45, 9876, 0.001)
3. **Direct Input**: Use the calculator controls

### Decimal Point Control
- **Left Arrow**: Move decimal point left (increase decimal places)
- **Right Arrow**: Move decimal point right (decrease decimal places)
- **Visual Indicator**: Red dot shows current decimal position

### Mathematical Operations
1. **Set First Number**: Manipulate beads to set your first number
2. **Choose Operation**: Press +, −, ×, or ÷
3. **Set Second Number**: Manipulate beads for the second number
4. **Calculate**: Press = to see the result
5. **Continue**: Result becomes the first number for next operation

### Bead Manipulation
- **Heaven Bead (5-value)**: Drag up/down or tap to toggle
- **Earth Beads (1-4 value)**: Drag up/down or tap individual beads
- **Visual Feedback**: Active beads are highlighted with different colors

## Technical Implementation

### Architecture
- **Provider Pattern**: State management using Provider package
- **Widget Composition**: Modular widget design for maintainability
- **Responsive Design**: Adaptive layouts for different screen sizes

### Key Components
- `AbacusModel`: Core business logic and state management
- `SorobanBoard`: Main abacus visualization
- `RodWidget`: Individual rod with bead interactions
- `CalculatorControls`: Mathematical operation interface
- `CalculationHistory`: Operation history display

### State Management
- Rod states (heaven/earth bead positions)
- Decimal point positioning
- Current mathematical operation
- Calculation history
- Stored values for chaining operations

## Getting Started

### Prerequisites
- Flutter SDK (3.8.1 or higher)
- Dart SDK
- Android Studio / Xcode (for mobile development)

### Installation
1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

### Building
- **Android**: `flutter build apk`
- **iOS**: `flutter build ios`
- **Web**: `flutter build web`
- **Desktop**: `flutter build windows/macos/linux`

## Soroban Principles Implemented

### Bi-quinary System
- **Heaven Bead**: Represents value 5 when moved toward the beam
- **Earth Beads**: Four beads, each representing value 1 when moved toward the beam
- **Digit Representation**: 0-9 can be represented by different bead combinations

### Decimal Notation
- **Rightmost Rod**: Typically represents units
- **Decimal Point**: User-configurable position for decimal numbers
- **Place Value**: Each rod represents a power of 10

### Mathematical Operations
- **Addition/Subtraction**: Uses complementary numbers for carrying
- **Multiplication/Division**: Standard methods optimized for speed
- **Carrying Logic**: Proper handling of place value overflow

## Future Enhancements

- [ ] Advanced mathematical functions (square root, percentages)
- [ ] Educational tutorials and step-by-step guides
- [ ] Practice problems and exercises
- [ ] Customizable bead colors and themes
- [ ] Export calculation results
- [ ] Multi-language support
- [ ] Accessibility features for visually impaired users

## Contributing

This is a PoC project demonstrating Flutter's capabilities for educational applications. Contributions are welcome for:
- Bug fixes and improvements
- Additional mathematical operations
- UI/UX enhancements
- Cross-platform optimizations
- Documentation improvements

## License

This project is open source and available under the MIT License.

---

**Note**: This app is designed as a Proof of Concept for educational purposes and demonstrates the implementation of traditional abacus functionality using modern mobile development techniques.
