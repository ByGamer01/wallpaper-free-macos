# Fondo

Vídeo en bucle como fondo de escritorio en macOS. Un solo archivo Swift, sin dependencias.

## Compilar

```bash
swiftc -O Fondo.swift -o Fondo
```

## Usar

```bash
./Fondo /ruta/a/video.mp4
```

Sin ruta, usa el último vídeo elegido o abre un selector. Icono en la barra de menú para cambiar de vídeo o salir. Funciona en todas las pantallas, sin sonido y sin capturar el ratón.
