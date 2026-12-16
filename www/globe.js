// --- WIREFRAME GLOBE ---
// Renders a rotating point-sphere on a <canvas id="globe-canvas"> element.
// If the canvas element is absent the script exits quietly instead of throwing.
(function () {
    const gc = document.getElementById("globe-canvas");
    if (!gc) return;
    const gCtx = gc.getContext("2d");
    if (!gCtx) return;

    const sphere = { points: [], rotation: 0 };
    const numPoints = 600;
    const GOLDEN_ANGLE = 2.399963; // ~2*pi/phi^2, Fibonacci sphere increment
    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    function sphereRadius() {
        return Math.max(40, Math.min(gc.width, gc.height) / 2 - 24);
    }

    function resizeGlobe() {
        gc.width = window.innerWidth;
        gc.height = window.innerHeight;
        initGlobe();
    }

    /**
     * Initializes the 3D sphere points using a Fibonacci Sphere algorithm.
     * This ensures an even distribution of points on the sphere surface.
     */
    function initGlobe() {
        const radius = sphereRadius();
        sphere.radius = radius;
        sphere.points = [];
        for (let i = 0; i < numPoints; i++) {
            const y = 1 - (i / (numPoints - 1)) * 2;
            const radiusAtY = Math.sqrt(Math.max(0, 1 - y * y));
            const theta = i * GOLDEN_ANGLE;

            const x = Math.cos(theta) * radiusAtY;
            const z = Math.sin(theta) * radiusAtY;
            sphere.points.push({ x: x * radius, y: y * radius, z: z * radius });
        }
    }

    /**
     * Renders the rotating wireframe globe.
     * Applies 3D rotation math and simple perspective projection.
     * Only front-hemisphere points (rz > 0) are drawn, with alpha
     * scaled by depth so the near side reads brighter than the limb.
     */
    function drawGlobe() {
        gCtx.clearRect(0, 0, gc.width, gc.height);
        const cx = gc.width / 2;
        const cy = gc.height / 2;
        const radius = sphere.radius || sphereRadius();

        if (!reduceMotion) sphere.rotation += 0.005;
        const cosR = Math.cos(sphere.rotation);
        const sinR = Math.sin(sphere.rotation);

        gCtx.fillStyle = "#00ff00";

        for (const p of sphere.points) {
            const rx = p.x * cosR - p.z * sinR;
            const rz = p.x * sinR + p.z * cosR;

            if (rz <= 0) continue; // back hemisphere — culled

            const scale = 400 / (400 - rz);
            const x2d = rx * scale + cx;
            const y2d = p.y * scale + cy;
            const size = 1.5 * scale;

            gCtx.globalAlpha = 0.25 + 0.75 * (rz / radius);
            gCtx.beginPath();
            gCtx.arc(x2d, y2d, size, 0, Math.PI * 2);
            gCtx.fill();
        }
        gCtx.globalAlpha = 1;
        requestAnimationFrame(drawGlobe);
    }

    window.addEventListener("resize", resizeGlobe);
    resizeGlobe();
    drawGlobe();
})();
