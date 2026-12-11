<div align="center">

# 💜 Kambio

**Calculadora y conversor de divisas en tiempo real para compras cotidianas en Venezuela.**

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

</div>

---

## ✨ Características principales

* **💱 Tasas actualizadas y respaldo offline:** Consulta automática y en paralelo de **Dólar BCV**, **Euro BCV** y **USDT (Paralelo)** mediante [DolarApi](https://ve.dolarapi.com/), con almacenamiento local en caché para seguir trabajando sin conexión y opción de **Tasa Manual**.
* **🧮 Calculadora integrada con edición táctil:** Visor multilínea con cursor interactivo (*pointer*) que permite tocar cualquier parte de una cuenta larga para corregir o insertar montos sin abrir el teclado nativo del sistema.
* **⚡ Conversión inteligente al vuelo (`$→Bs` / `Bs→$`):** Convierte únicamente el término donde está ubicado el cursor dentro de una misma operación, facilitando mezclar precios en divisas y bolívares en una sola cuenta.
* **🔄 Cambio directo de moneda base:** Alterna entre **USD / EUR** y **Bolívares (Bs.)** tocando directamente la tarjeta de resultado correspondiente, con copiado rápido al portapapeles en un toque.
* **🌓 Modo Claro y Modo Oscuro:** Paleta diseñada en tonos **Violeta Intenso** y acentos **Verde Menta / Teal** con soporte para alternar entre tema claro y oscuro.

---

## 📁 Arquitectura del proyecto

```text
lib/
├── main.dart                         # Punto de entrada de la aplicación
├── models/
│   └── tasa_model.dart               # Modelo de datos y serialización JSON de tasas
├── screens/
│   └── home_screen.dart              # Pantalla principal y lógica de cálculo/conversión
├── services/
│   └── tasa_service.dart             # Consumo paralelo de API y caché local
├── theme/
│   └── app_theme.dart                # Paleta de colores y temas claro/oscuro (Material 3)
├── utils/
│   └── formateadores.dart            # Formateo numérico y monetario
└── widgets/
    ├── barra_tasas.dart              # Selector desplegable de tasas, tema y sincronización
    ├── caja_resultado_moneda.dart    # Tarjetas interactivas de totales y copiado rápido
    ├── teclado_calculadora.dart      # Teclado numérico con botón de conversión al vuelo
    └── visor_expresion.dart          # Visor multilínea con cursor táctil
```

---

## 🛠️ Tecnologías y paquetes utilizados

* **Framework:** Flutter (Material 3)
* **Lenguaje:** Dart
* **Dependencias principales:**
  * [`http`](https://pub.dev/packages/http) — Peticiones HTTP para obtener las tasas oficiales y paralelas.
  * [`math_expressions`](https://pub.dev/packages/math_expressions) — Evaluación segura de expresiones matemáticas en tiempo real.
  * [`shared_preferences`](https://pub.dev/packages/shared_preferences) — Persistencia local de tasas para uso sin conexión.
  * [`flutter_launcher_icons`](https://pub.dev/packages/flutter_launcher_icons) — Generación automatizada de íconos nativos para Android.

---

## 🚀 Instalación y ejecución local

1. **Clona el repositorio:**
   ```bash
   git clone [https://github.com/roxanita17/Calculadora-de-dolar.git](https://github.com/roxanita17/Calculadora-de-dolar.git)
   cd Calculadora-de-dolar
   ```

2. **Instala las dependencias:**
   ```bash
   flutter pub get
   ```

3. **Ejecuta la aplicación en un dispositivo o emulador:**
   ```bash
   flutter run
   ```

4. **Generar APK de producción (opcional):**
   ```bash
   flutter build apk --release
   ```
   El instalador se generará en `build/app/outputs/flutter-apk/app-release.apk`.