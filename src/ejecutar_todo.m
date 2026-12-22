function ejecutar_todo()
% =========================================================================
% SCRIPT MAESTRO - REPRODUCCIÓN AUTOMÁTICA DE TODAS LAS SIMULACIONES
% Entorno de ejecución: GNU Octave (Versión 8.2.0 o superior)
% =========================================================================
    clc; clear; close all;

    disp('=====================================================');
    disp('  INICIANDO GENERACIÓN DE SIMULACIONES Y GRÁFICAS    ');
    disp('=====================================================');

    % Crear la carpeta 'pics' si no existe en el directorio de trabajo
    carpeta_figs = 'pics';
    if ~exist(carpeta_figs, 'dir')
        mkdir(carpeta_figs);
        fprintf('Carpeta "%s" creada exitosamente.\n', carpeta_figs);
    end

    disp('1. Ejecutando patrones de radiación polares en dB...');
    radiacion();

    disp('2. Ejecutando cálculo de resistencia de radiación...');
    resistencia_radiacion();

    disp('3. Ejecutando análisis de directividad máxima...');
    directividad();

    disp('4. Ejecutando análisis comparativo con modelo de Fresnel...');
    analisis_dielectrico();

    disp('5. Ejecutando espectro angular de coeficientes de Fresnel...');
    fresnel_angular();

    disp('6. Ejecutando curva de error resistencia de radiación relativo Fano vs. Fresnel...');
    error_resistencia_fano_fresnel();

    disp('7. Ejecutando mapa parametrizado 2-D de directividad...');
    mapa_parametrico_2d();

    disp('8. Ejecutando referencia exacta de Sommerfeld frente a los dos modelos...');
    referencia_sommerfeld();

    disp('=====================================================');
    disp('  ¡PROCESO COMPLETADO! TODAS LAS FIGURAS GENERADAS.  ');
    disp('=====================================================');
end
