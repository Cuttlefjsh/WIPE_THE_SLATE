uniform float time;

// Псевдослучайная функция для 2D вектора
float rand(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

// Полноценный плавный 2D шум
float noise2d(vec2 st) {
    vec2 i = floor(st);
    vec2 f = fract(st);

    // Четыре угла плитки пикселей
    float a = rand(i);
    float b = rand(i + vec2(1.0, 0.0));
    float c = rand(i + vec2(0.0, 1.0));
    float d = rand(i + vec2(1.0, 1.0));

    // Плавная интерполяция по обеим осям (Cubic Hermite Curve)
    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    // 1. Масштабируем экранные координаты. 
    // Множитель 0.02 определяет РАЗМЕР пятен витилиго (чем меньше число, тем крупнее пятна)
    vec2 uv = screen_coords * 0.5;

    // Медленно сдвигаем сетку шума по диагонали (0.2 — скорость дрейфа пятен)
    uv += vec2(time * 0.2, time * 0.1);

    // 2. Получаем значение шума для текущей точки экрана
    float n = noise2d(uv);

    // 3. Создаем «дыхание» порога во времени с помощью синуса.
    // Порог будет плавно колебаться, заставляя пятна расти и уменьшаться.
    float threshold = 0.5 + sin(time * 0.2) * 0.25;

    // 4. Функция smoothstep делает границы пятен четкими, но слегка сглаженными (без лесенок)
    // Если шум меньше порога — линия видна, если больше — "съедается"
    float mask = smoothstep(threshold - 0.05, threshold + 0.05, n);

    vec4 finalColor = color;
    finalColor.a = mask; // Применяем маску пятен к прозрачности контура

    return finalColor;
}



