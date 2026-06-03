%  Actividad 6.1 - Seguimiento de Trayectorias
clear all; close all; clc;

trayectoria = 'a';   % a, b, c, d, e, f, g, h

%  Parametros por cada trayectoria
switch trayectoria
    case 'a'
        ts = 0.05; tf = 31.5; K_gain = 20;
        axis_lim = [-4 4 -3 3 0 1];
        nombre = 'a) Lissajous: x=2cos(0.2t), y=2sin(0.4t)';
    case 'b'
        ts = 0.05; tf = 31.5; K_gain = 15;
        axis_lim = [-5 35 -2 10 0 1];
        nombre = 'b) Cicloide: x=t-3sin(t), y=4-3cos(t)';
    case 'c'
        ts = 0.04; tf = 31.5; K_gain = 18;
        axis_lim = [-5 5 -6 6 0 1];
        nombre = 'c) x=3cos(t)-cos(3t), y=4sin(3t)';
    case 'd'
        ts = 0.03; tf = 31.5; K_gain = 15;
        axis_lim = [-3 3 -3 3 0 1];
        nombre = 'd) Espirógrafica multicoseno';
    case 'e'
        ts = 0.03; tf = 31.5; K_gain = 8;
        axis_lim = [-30 30 -30 30 0 1];
        nombre = 'e) Epicicloide: x=17cos(t)+7cos(17+7t)';
    case 'f'
        ts = 0.05; tf = 31.5; K_gain = 25;
        axis_lim = [-4 4 -4 4 0 1];
        nombre = 'f) Circulo: x=2cos(t), y=2sin(t)';
    case 'g'
        ts = 0.05; tf = 20;   K_gain = 12;
        axis_lim = [-5 105 -5 105 0 1];
        nombre = 'g) x=5t-4sin(t), y=5t-4cos(t)';
    case 'h'
        ts = 0.04; tf = 31.5; K_gain = 20;
        axis_lim = [-7 7 -7 7 0 1];
        nombre = 'h) Hipotrocoide: x=4cos(t)+cos(4t)';
end

% Tiempo y trayectoria
t = 0:ts:tf;
N = length(t);

switch trayectoria
    case 'a'
        hxd  =  2*cos(0.2*t);        hyd  =  2*sin(0.4*t);
        hxdp = -2*0.2*sin(0.2*t);    hydp =  2*0.4*cos(0.4*t);
    case 'b'
        hxd  = t - 3*sin(t);          hyd  = 4 - 3*cos(t);
        hxdp = 1 - 3*cos(t);          hydp = 3*sin(t);
    case 'c'
        hxd  =  3*cos(t) - cos(3*t);  hyd  =  4*sin(3*t);
        hxdp = -3*sin(t) + 3*sin(3*t);hydp =  12*cos(3*t);
    case 'd'
        hxd  =  cos(t) + 0.5*cos(7*t) + (1/3)*sin(17*t);
        hyd  =  sin(t) + 0.5*sin(7*t) + (1/3)*cos(17*t);
        hxdp = -sin(t) - 3.5*sin(7*t) + (17/3)*cos(17*t);
        hydp =  cos(t) + 3.5*cos(7*t) - (17/3)*sin(17*t);
    case 'e'
        hxd  =  17*cos(t) + 7*cos(17+7*t);
        hyd  =  17*sin(t) - 7*sin(17+7*t);
        hxdp = -17*sin(t) - 49*sin(17+7*t);
        hydp =  17*cos(t) - 49*cos(17+7*t);
    case 'f'
        hxd  =  2*cos(t);   hyd  =  2*sin(t);
        hxdp = -2*sin(t);   hydp =  2*cos(t);
    case 'g'
        hxd  = 5*t - 4*sin(t);  hyd  = 5*t - 4*cos(t);
        hxdp = 5 - 4*cos(t);    hydp = 5 + 4*sin(t);
    case 'h'
        hxd  =  4*cos(t) + cos(4*t);   hyd  =  4*sin(t) - sin(4*t);
        hxdp = -4*sin(t) - 4*sin(4*t); hydp =  4*cos(t) - 4*cos(4*t);
end

%  Condiciones Iniciales
x1  = zeros(1, N+1);   y1  = zeros(1, N+1);
phi = zeros(1, N+1);
hx  = zeros(1, N+1);   hy  = zeros(1, N+1);

% Robot arranca en el primer punto de la trayectoria
x1(1)  = hxd(1);   y1(1)  = hyd(1);
hx(1)  = x1(1);    hy(1)  = y1(1);
phi(1) = atan2(hydp(1), hxdp(1));

v     = zeros(1, N);
w     = zeros(1, N);
Error = zeros(1, N);
K     = K_gain * eye(2);

%  Configuracion de la escena
scene = figure;
set(scene, 'Color', 'white');
sizeScreen = get(0, 'ScreenSize');
set(scene, 'position', sizeScreen);
set(scene, 'Name', ['Actividad 6.1 - ' nombre]);

% animación 3D del robot
ax_robot = subplot(2,3,[1 2 4 5]);
set(gca, 'FontWeight', 'bold');
camlight('headlight');
axis equal; grid on; box on;
xlabel('x(m)'); ylabel('y(m)'); zlabel('z(m)');
view([-0.1 90]);
axis(axis_lim);
title(['Seguimiento en Tiempo Real  |  ' nombre], 'FontWeight','bold');
hold on;

% Dibujar trayectoria deseada completa (verde) desde el inicio
H_des = plot3(hxd, hyd, zeros(1,N), 'g-', 'LineWidth', 2);

% Trayectoria recorrida por el robot (roja, empieza vacía)
H_real = plot3(hx(1), hy(1), 0, 'r-', 'LineWidth', 2);

% Punto actual (robot) - marcador naranja
H_punto = plot3(hx(1), hy(1), 0, 'o', ...
    'MarkerSize', 12, 'MarkerFaceColor', [1 0.5 0], 'MarkerEdgeColor','k');

% Flecha de orientación
arrow_len = (axis_lim(2)-axis_lim(1)) * 0.05;
H_arrow = quiver3(hx(1), hy(1), 0, ...
    arrow_len*cos(phi(1)), arrow_len*sin(phi(1)), 0, ...
    0, 'b', 'LineWidth', 2.5, 'MaxHeadSize', 2);

legend('Deseada','Robot','Posición actual','Orientación','Location','best');

% Subplot velocidad lineal
ax_v = subplot(2,3,3);
H_v = plot(t(1), v(1), 'b-', 'LineWidth', 1.8); grid on; box on;
xlabel('Tiempo [s]'); ylabel('m/s');
title('Velocidad Lineal v(t)', 'FontWeight','bold');
xlim([0 tf]); ylim([-30 30]);

% Subplot error de posición
ax_err = subplot(2,3,6);
H_err = plot(t(1), Error(1), 'r-', 'LineWidth', 1.8); grid on; box on;
xlabel('Tiempo [s]'); ylabel('[metros]');
title('Error de posición ||e(t)||', 'FontWeight','bold');
xlim([0 tf]); ylim([0 5]);

% Control
step = 1;  % cada cuántos pasos redibujar (1 = máxima fluidez)

for k = 1:step:N

    % Control
    hxe = hxd(k) - hx(k);
    hye = hyd(k) - hy(k);
    Error(k) = sqrt(hxe^2 + hye^2);

    J      = [cos(phi(k)) -sin(phi(k)); sin(phi(k)) cos(phi(k))];
    hdp    = [hxdp(k); hydp(k)];
    he     = [hxe; hye];
    qpRef  = pinv(J) * (hdp + K*he);

    v(k) = qpRef(1);
    w(k) = qpRef(2);

    phi(k+1) = phi(k) + w(k)*ts;
    x1(k+1)  = x1(k)  + ts*v(k)*cos(phi(k));
    y1(k+1)  = y1(k)  + ts*v(k)*sin(phi(k));
    hx(k+1)  = x1(k+1);
    hy(k+1)  = y1(k+1);

    % Animacion
    % Actualizar trayectoria recorrida
    set(H_real,  'XData', hx(1:k), 'YData', hy(1:k), 'ZData', zeros(1,k));

    % Actualizar marcador de posición actual
    set(H_punto, 'XData', hx(k), 'YData', hy(k), 'ZData', 0);

    % Actualizar flecha de orientación
    set(H_arrow, ...
        'XData', hx(k), 'YData', hy(k), 'ZData', 0, ...
        'UData', arrow_len*cos(phi(k)), ...
        'VData', arrow_len*sin(phi(k)), ...
        'WData', 0);

    % Actualizar subplots live
    set(H_v,   'XData', t(1:k),   'YData', v(1:k));
    set(H_err, 'XData', t(1:k),   'YData', Error(1:k));

    % Auto-escalar eje Y del error
    if k > 5
        axes(ax_err); %#ok<LAXES>
        ylim([0, max(Error(1:k))*1.2 + 0.01]);
    end

    drawnow limitrate;
    pause(ts);
end

%  Graficas de velocidad y trayectoria
graph = figure('Color','white');
set(graph, 'position', sizeScreen);
sgtitle(['Resultados Finales  |  ' nombre], 'FontSize',13,'FontWeight','bold');

subplot(311)
plot(t, v, 'b', 'LineWidth', 2); grid on;
xlabel('Tiempo [s]'); ylabel('m/s');
legend('Velocidad Lineal (v)');

subplot(312)
plot(t, w, 'g', 'LineWidth', 2); grid on;
xlabel('Tiempo [s]'); ylabel('[rad/s]');
legend('Velocidad Angular (w)');

subplot(313)
plot(t, Error, 'r', 'LineWidth', 2); grid on;
xlabel('Tiempo [s]'); ylabel('[metros]');
legend('Error de posicion (m)');

fprintf('\n--- Trayectoria %s | ts=%.3f s | K=%d | tf=%.1f s ---\n', ...
        upper(trayectoria), ts, K_gain, tf);
fprintf('Error final:    %.6f m\n', Error(end));
fprintf('Error maximo:   %.6f m\n', max(Error));
fprintf('Error promedio: %.6f m\n', mean(Error));