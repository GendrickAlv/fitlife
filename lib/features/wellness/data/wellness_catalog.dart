import '../models/wellness_category.dart';
import '../models/wellness_tip.dart';

/// Catálogo local 100 % offline de consejos educativos de bienestar (RF-11).
class WellnessCatalog {
  const WellnessCatalog._();

  static final DateTime _consultationDate = DateTime(2026, 11, 30);

  /// Entradas curadas y verificadas con fuentes oficiales o revisadas por pares.
  static final List<WellnessTip> rawEntries = List.unmodifiable(<WellnessTip>[
    WellnessTip(
      id: 'hydration_daily_intake',
      category: WellnessCategory.hydration,
      title: 'Referencia diaria de ingesta total de agua',
      summary:
          'Los valores orientativos para adultos parten de 2,0 L en mujeres y 2,5 L en hombres sumando bebidas y alimentos.',
      keyPoints: const <String>[
        'Mujeres adultas: referencia de 2,0 L/día de agua total.',
        'Hombres adultos: referencia de 2,5 L/día de agua total.',
        'Alrededor del 80 % suele llegar por bebidas y el 20 % desde los alimentos.',
      ],
      guidance:
          'La Autoridad Europea de Seguridad Alimentaria (EFSA) define estas ingestas adecuadas para adultos y personas mayores en condiciones de temperatura y actividad física moderadas. El agua total incluye agua simple, otras bebidas y la humedad presente en frutas, verduras y comidas cotidianas.',
      primarySource:
          'Scientific Opinion on Dietary Reference Values for water (EFSA Journal 2010;8(3):1459)',
      institution: 'Autoridad Europea de Seguridad Alimentaria (EFSA)',
      sourceUrl: 'https://doi.org/10.2903/j.efsa.2010.1459',
      reviewedAt: _consultationDate,
      applicability:
          'Población adulta y mayor sana en ambiente templado y actividad moderada. Las necesidades aumentan con calor, ejercicio, embarazo o lactancia; en patología renal o cardíaca debe seguirse indicación clínica.',
    ),
    WellnessTip(
      id: 'hydration_plain_water',
      category: WellnessCategory.hydration,
      title: 'Priorizar agua simple frente a bebidas azucaradas',
      summary:
          'Elegir agua simple aporta hidratación sin calorías añadidas y ayuda a reducir el consumo de azúcares libres.',
      keyPoints: const <String>[
        'Sustituir refrescos o bebidas energéticas reduce calorías líquidas.',
        'Evitar la deshidratación previene menor claridad mental, cambios de ánimo y sobrecalentamiento.',
        'Llevar una botella reutilizable facilita tomas repartidas durante el día.',
      ],
      guidance:
          'Los CDC destacan que el agua simple ayuda a regular la temperatura corporal, lubricar articulaciones y eliminar desechos sin añadir azúcar ni calorías. Cuando se busca variedad sin azúcares añadidos, pueden alternarse agua con rodaja de fruta, infusiones o café sin endulzar.',
      primarySource: 'About Water and Healthier Drinks',
      institution:
          'Centros para el Control y la Prevención de Enfermedades (CDC)',
      sourceUrl:
          'https://www.cdc.gov/healthy-weight-growth/water-healthy-drinks',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos en hábitos cotidianos de hidratación. No constituye una pauta dietética individualizada; ante fiebre alta, vómitos o diarrea persistente se requiere valoración sanitaria.',
    ),
    WellnessTip(
      id: 'hydration_exercise_sweat',
      category: WellnessCategory.hydration,
      title: 'Reponer líquidos según sudoración al entrenar',
      summary:
          'Beber de forma gradual evita pérdidas superiores al 2 % del peso corporal en sesiones prolongadas o calurosas.',
      keyPoints: const <String>[
        'Evitar déficits hídricos mayores al 2 % del peso corporal durante el esfuerzo.',
        'La tasa de sudoración habitual oscila ampliamente entre 0,5 y 2,0 L/h.',
        'En sesiones de más de 1 hora conviene incluir sodio y carbohidratos.',
      ],
      guidance:
          'El posicionamiento del ACSM explica que una pérdida superior al 2 % del peso corporal por sudor deteriora la termorregulación y el rendimiento aeróbico. Observar la variación de peso antes y después de entrenar ayuda a estimar cuánto líquido reponer gradualmente tras finalizar, sin forzar ingestas excesivas en esfuerzos breves.',
      primarySource:
          'Exercise and Fluid Replacement (Sawka et al., 2007, Med Sci Sports Exerc 39(2):377-390)',
      institution: 'American College of Sports Medicine (ACSM)',
      sourceUrl: 'https://doi.org/10.1249/mss.0b013e31802ca597',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos sanos que realizan ejercicio prolongado o en ambientes cálidos. Evitar beber por encima de las pérdidas por sudor en esfuerzos suaves para no provocar hiponatremia.',
    ),
    WellnessTip(
      id: 'training_aerobic_weekly',
      category: WellnessCategory.training,
      title: 'Acumular 150 a 300 minutos aeróbicos por semana',
      summary:
          'Repartir movimiento moderado o vigoroso durante la semana protege la salud cardiovascular y metabólica.',
      keyPoints: const <String>[
        'Objetivo semanal adulto: 150–300 min moderados o 75–150 min vigorosos.',
        'Se pueden combinar ambas intensidades de forma equivalente.',
        'Cualquier volumen de actividad es mejor que la inactividad total.',
      ],
      guidance:
          'Las directrices de la OMS de 2020 indican que los adultos pueden repartir el volumen aeróbico semanal de forma flexible a lo largo de la semana y combinar intensidades moderada y vigorosa de manera equivalente; cualquier nivel de actividad aporta beneficios frente al sedentarismo.',
      primarySource:
          'World Health Organization 2020 guidelines on physical activity and sedentary behaviour (Bull et al., 2020, Br J Sports Med 54(24):1451-1462)',
      institution: 'Organización Mundial de la Salud (OMS)',
      sourceUrl: 'https://doi.org/10.1136/bjsports-2020-102955',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos de 18 a 64 años (y mayores de 65 adaptando el ritmo). Personas con síntomas cardiovasculares, embarazo de riesgo o patología crónica deben consultar antes con su equipo sanitario.',
    ),
    WellnessTip(
      id: 'training_strength_frequency',
      category: WellnessCategory.training,
      title: 'Trabajar fuerza muscular dos o más días a la semana',
      summary:
          'Entrenar los grandes grupos musculares ayuda a conservar masa muscular, densidad ósea y estabilidad articular.',
      keyPoints: const <String>[
        'Frecuencia recomendada: al menos 2 días por semana de intensidad moderada o mayor.',
        'Incluir piernas, caderas, espalda, abdomen, pecho, hombros y brazos.',
        'Sirve peso corporal, bandas elásticas, mancuernas o tareas de resistencia.',
      ],
      guidance:
          'Tanto los CDC como la OMS señalan el fortalecimiento muscular como complemento esencial del ejercicio aeróbico. Mantener la fuerza funcional facilita actividades diarias como subir escaleras, cargar peso y proteger las articulaciones, además de contribuir al control de la glucosa.',
      primarySource: 'Physical Activity Basics: Guidelines for Adults',
      institution:
          'Centros para el Control y la Prevención de Enfermedades (CDC)',
      sourceUrl:
          'https://www.cdc.gov/physical-activity-basics/guidelines/adults.html',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos sanos con ejercicios adaptados a su experiencia. No prescribe cargas específicas ni sustituye fisioterapia en lesiones activas.',
    ),
    WellnessTip(
      id: 'training_progression_rest_sets',
      category: WellnessCategory.training,
      title: 'Progresar de forma gradual y pausar entre series',
      summary:
          'Ajustar la frecuencia semanal y el descanso entre series permite sostener la técnica y evitar sobrecargas.',
      keyPoints: const <String>[
        'En nivel inicial se recomiendan 2–3 días semanales dejando recuperación entre sesiones.',
        'En trabajo moderado suelen usarse pausas de 1–2 min entre series.',
        'En series pesadas de fuerza máxima se recomiendan pausas de 3–5 min.',
      ],
      guidance:
          'El modelo de progresión del ACSM subraya que la adaptación muscular y del tejido conectivo exige aumentos graduales de volumen o carga y días programados de recuperación. Respetar pausas suficientes entre series mantiene la calidad del movimiento y reduce el riesgo de sobreentrenamiento.',
      primarySource:
          'Progression Models in Resistance Training for Healthy Adults (Ratamess et al., 2009, Med Sci Sports Exerc)',
      institution: 'American College of Sports Medicine (ACSM)',
      sourceUrl: 'https://doi.org/10.1249/MSS.0b013e3181915670',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos que practican entrenamiento de fuerza recreativo. Priorizar técnica limpia antes de incrementar resistencia o frecuencia.',
    ),
    WellnessTip(
      id: 'rest_sleep_duration',
      category: WellnessCategory.rest,
      title: 'Dormir 7 o más horas de forma regular cada noche',
      summary:
          'El consenso científico sitúa el mínimo adulto en 7 horas nocturnas para sostener salud física y cognitiva.',
      keyPoints: const <String>[
        'Adultos de 18 a 60 años: 7 o más horas de sueño por noche.',
        'Dormir menos de 7 h de forma habitual aumenta fatiga y riesgo cardiometabólico.',
        'Más de 9 horas puede ser adecuado en adultos jóvenes o al recuperar deuda de sueño.',
      ],
      guidance:
          'La declaración conjunta de la AASM y la Sleep Research Society concluyó que dormir menos de 7 horas de manera sostenida se asocia con peor regulación inmunitaria, metabólica, cardiovascular y atencional. Más de 9 horas puede resultar apropiado en adultos jóvenes o personas que recuperan deuda de sueño.',
      primarySource:
          'Recommended Amount of Sleep for a Healthy Adult: A Joint Consensus Statement (Watson et al., 2015, SLEEP 38(6):843-844)',
      institution:
          'American Academy of Sleep Medicine (AASM) y Sleep Research Society (SRS)',
      sourceUrl: 'https://doi.org/10.5665/sleep.4716',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos de 18 a 60 años en condiciones habituales; para mayores de 60 años o situaciones clínicas específicas, consultar referencias por edad. Si persiste somnolencia diurna o pausas respiratorias nocturnas pese a dormir lo suficiente, consultar con un especialista.',
    ),
    WellnessTip(
      id: 'rest_sleep_hygiene',
      category: WellnessCategory.rest,
      title: 'Mantener horarios fijos, luz diurna y dormitorio fresco',
      summary:
          'Anclar la hora de despertar y reducir estímulos nocturnos ayuda al ritmo circadiano a conciliar el sueño.',
      keyPoints: const <String>[
        'Acostarse y levantarse a la misma hora incluso los fines de semana.',
        'Exponerse a luz natural durante el día y apagar pantallas 30–60 min antes de dormir.',
        'Evitar cafeína hasta 8 h antes de acostarse y comidas pesadas tarde.',
      ],
      guidance:
          'El NHLBI recomienda mantener un entorno oscuro, silencioso y fresco, reservar la cama para descansar y realizar una rutina breve de desconexión antes de dormir. Aunque el alcohol produce somnolencia inicial, fragmenta el sueño profundo durante la segunda mitad de la noche.',
      primarySource:
          'Sleep Deprivation and Deficiency — Healthy Sleep Habits',
      institution: 'National Heart, Lung, and Blood Institute (NIH / NHLBI)',
      sourceUrl:
          'https://www.nhlbi.nih.gov/health/sleep-deprivation/healthy-sleep-habits',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos con horarios irregulares o dificultad ocasional para conciliar el sueño. El insomnio crónico requiere evaluación clínica especializada.',
    ),
    WellnessTip(
      id: 'recovery_post_exercise',
      category: WellnessCategory.recovery,
      title: 'Combinar descanso y alivio muscular tras sesiones intensas',
      summary:
          'Estrategias como masaje suave, frío puntual o movimiento ligero ayudan a modular la fatiga percibida.',
      keyPoints: const <String>[
        'El masaje mostró mayor eficacia consistente frente a agujetas y fatiga percibida.',
        'La inmersión en frío contribuye a atenuar inflamación aguda tras esfuerzos muy altos.',
        'La recuperación activa suave aporta alivio moderado de la sensación de fatiga.',
      ],
      guidance:
          'La revisión sistemática con metaanálisis de Dupuy y colaboradores (2018) comparó técnicas habituales de recuperación post-ejercicio. Sus resultados muestran que elegir la estrategia según el tipo de fatiga —priorizando descanso adecuado y medidas suaves— ayuda a recuperar sensaciones sin añadir carga extra innecesaria.',
      primarySource:
          'An Evidence-Based Approach for Choosing Post-exercise Recovery Techniques to Reduce Markers of Muscle Damage, Soreness, Fatigue, and Inflammation (Dupuy et al., 2018, Front Physiol 9:403)',
      institution: 'Frontiers in Physiology (metaanálisis revisado por pares)',
      sourceUrl: 'https://doi.org/10.3389/fphys.2018.00403',
      reviewedAt: _consultationDate,
      applicability:
          'Personas activas tras entrenamientos exigentes con dolor muscular tardío habitual. Un dolor agudo localizado en articulación o inflamación persistente requiere valoración médica.',
    ),
    WellnessTip(
      id: 'recovery_sleep_adaptation',
      category: WellnessCategory.recovery,
      title: 'Proteger el sueño nocturno como base de la recuperación',
      summary:
          'Dormir mal tras entrenar deteriora la respuesta fisiológica, la atención y la percepción de esfuerzo.',
      keyPoints: const <String>[
        'La restricción de sueño reduce rendimiento cognitivo y tolerancia al esfuerzo.',
        'La privación de sueño altera la recuperación percibida y la respuesta fisiológica al ejercicio.',
        'Ninguna técnica pasiva sustituye a noches regulares de sueño reparador.',
      ],
      guidance:
          'La revisión de Fullagar y colaboradores (2015) documenta cómo la pérdida de sueño altera la recuperación percibida y la respuesta fisiológica al ejercicio. En semanas de mayor carga física, asegurar horas suficientes de sueño resulta la medida de recuperación más consistente y accesible.',
      primarySource:
          'Sleep and Athletic Performance: The Effects of Sleep Loss on Exercise Performance, and Physiological and Cognitive Responses to Exercise (Fullagar et al., 2015, Sports Med 45(2):161-186)',
      institution: 'Sports Medicine (revisión científica)',
      sourceUrl: 'https://doi.org/10.1007/s40279-014-0260-0',
      reviewedAt: _consultationDate,
      applicability:
          'Deportistas recreativos y adultos en bloques de entrenamiento frecuente. No sustituye pautas médicas ante trastornos del sueño.',
    ),
    WellnessTip(
      id: 'mobility_static_stretching',
      category: WellnessCategory.mobility,
      title: 'Estirar con suavidad dos o tres días por semana',
      summary:
          'Sostener cada estiramiento estático 10 a 30 segundos sin dolor ayuda a conservar la amplitud articular.',
      keyPoints: const <String>[
        'Frecuencia mínima: 2–3 días por semana; mayor beneficio si se practica a diario.',
        'Mantener 10–30 s por posición en adultos (30–60 s en personas mayores).',
        'Acumular alrededor de 60 s por grupo muscular hasta notar tirantez leve.',
      ],
      guidance:
          'El posicionamiento del ACSM (Garber et al., 2011) recomienda realizar cada estiramiento hasta el punto de sentir tirantez o leve molestia, sin forzar dolor agudo. Repetir cada posición 2 a 4 veces permite acumular alrededor de 60 segundos por ejercicio.',
      primarySource:
          'Quantity and Quality of Exercise for Developing and Maintaining Cardiorespiratory, Musculoskeletal, and Neuromotor Fitness in Apparently Healthy Adults (Garber et al., 2011, Med Sci Sports Exerc 43(7):1334-1359)',
      institution: 'American College of Sports Medicine (ACSM)',
      sourceUrl: 'https://doi.org/10.1249/MSS.0b013e318213fefb',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos aparentemente sanos. Evitar forzar articulaciones hipermovibles o zonas con dolor agudo reciente.',
    ),
    WellnessTip(
      id: 'mobility_dynamic_warmup',
      category: WellnessCategory.mobility,
      title: 'Preferir movilidad dinámica antes de esfuerzos de fuerza',
      summary:
          'Movilizar articulaciones de forma activa prepara el cuerpo sin atenuar la fuerza inmediata de la sesión.',
      keyPoints: const <String>[
        'Estiramientos estáticos ≥60 s por músculo justo antes pueden reducir fuerza puntual.',
        'La movilidad dinámica mantiene o favorece el rendimiento inmediato.',
        'Reservar estiramientos estáticos largos para el final o días aparte.',
      ],
      guidance:
          'La revisión sistemática de Behm y colaboradores (2016) mostró que sostener estiramientos estáticos largos justo antes de acciones explosivas o de fuerza máxima puede disminuir de forma transitoria la activación muscular. Incorporar movimientos articulares amplios y progresivos en el calentamiento evita ese efecto y mejora la preparación.',
      primarySource:
          'Acute effects of muscle stretching on physical performance, range of motion, and injury incidence in healthy active individuals: a systematic review (Behm et al., 2016, Appl Physiol Nutr Metab 41(1):1-11)',
      institution: 'Applied Physiology, Nutrition, and Metabolism',
      sourceUrl: 'https://doi.org/10.1139/apnm-2015-0235',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos activos antes de sesiones de fuerza, carrera o deporte. Ajustar el rango de movimiento a la comodidad articular de cada persona.',
    ),
    WellnessTip(
      id: 'mobility_balance_functional',
      category: WellnessCategory.mobility,
      title: 'Entrenar equilibrio y fuerza funcional desde los 65 años',
      summary:
          'La actividad multicomponente tres o más días por semana protege la autonomía y ayuda a prevenir caídas.',
      keyPoints: const <String>[
        'Frecuencia recomendada desde los 65 años: 3 o más días por semana.',
        'Combinar equilibrio funcional, coordinación y fortalecimiento muscular.',
        'Adaptar apoyos estables al practicar cambios de peso o apoyo monopodal.',
      ],
      guidance:
          'Las directrices de la OMS (2020) recomiendan a todas las personas de 65 años o más integrar actividades multicomponentes de intensidad moderada o mayor. Ejercicios sencillos como levantarse de una silla, subir escalones o practicar equilibrio junto a un apoyo seguro mejoran la capacidad funcional cotidiana.',
      primarySource:
          'WHO guidelines on physical activity and sedentary behaviour (ISBN 978-92-4-001512-8)',
      institution: 'Organización Mundial de la Salud (OMS)',
      sourceUrl: 'https://www.who.int/publications/i/item/9789240015128',
      reviewedAt: _consultationDate,
      applicability:
          'Especialmente dirigido a personas de 65 años o más, útil también en adultos con menor estabilidad. Practicar cerca de un punto de apoyo seguro si existe riesgo de caída.',
    ),
    WellnessTip(
      id: 'daily_reduce_sedentary',
      category: WellnessCategory.dailyActivity,
      title: 'Interrumpir el tiempo sentado con movimiento ligero',
      summary:
          'Reemplazar horas prolongadas sentado por actividad ligera cotidiana aporta beneficios medibles para la salud.',
      keyPoints: const <String>[
        'La actividad ligera diaria (caminar suave, tareas domésticas) suma protección real.',
        'Permanecer sentado ≥9,5–10 h/día se asocia con mayor riesgo a largo plazo.',
        'Cualquier pausa activa de pie o caminando cuenta frente al sedentarismo.',
      ],
      guidance:
          'El metaanálisis armonizado de Ekelund y colaboradores (2019, con acelerometría en más de 36.000 adultos) y las guías de la OMS de 2020 coinciden en que moverse más a cualquier intensidad —incluso ligera— reduce de forma notable los riesgos vinculados al sedentarismo prolongado.',
      primarySource:
          'Dose-response associations between accelerometry measured physical activity and sedentary time and all cause mortality: systematic review and harmonised meta-analysis (Ekelund et al., 2019, BMJ 366:l4570)',
      institution: 'The BMJ (revisión sistemática y metaanálisis)',
      sourceUrl: 'https://doi.org/10.1136/bmj.l4570',
      reviewedAt: _consultationDate,
      applicability:
          'Adultos (evidencia principal en mediana edad y mayores) con jornadas prolongadas en posición sentada. Compatible con cualquier nivel inicial de movilidad.',
    ),
    WellnessTip(
      id: 'daily_step_targets',
      category: WellnessCategory.dailyActivity,
      title: 'Ajustar metas realistas de pasos diarios según la edad',
      summary:
          'Los beneficios más claros frente al sedentarismo aparecen entre 6.000 y 10.000 pasos diarios según el grupo de edad.',
      keyPoints: const <String>[
        'Menores de 60 años: mayor beneficio estabilizado entre 8.000 y 10.000 pasos/día.',
        'De 60 años o más: meseta principal entre 6.000 y 8.000 pasos/día.',
        'Subir desde niveles bajos (p. ej. ~3.500 pasos) ya aporta una mejora sustancial.',
      ],
      guidance:
          'El metaanálisis de Paluch y colaboradores (2022, The Lancet Public Health) evaluó 15 cohortes internacionales con 47.471 adultos y mostró que el clásico listón único de 10.000 pasos no es indispensable para obtener beneficios claros. Escoger una meta progresiva acorde a tu punto de partida resulta más sostenible.',
      primarySource:
          'Daily steps and all-cause mortality: a meta-analysis of 15 international cohorts (Paluch et al., 2022, Lancet Public Health)',
      institution: 'The Lancet Public Health',
      sourceUrl: 'https://doi.org/10.1016/S2468-2667(21)00302-9',
      reviewedAt: _consultationDate,
      applicability:
          'Población adulta general como referencia educativa para metas cotidianas de caminata. No constituye prescripción médica ante limitación osteoarticular o dolor al caminar.',
    ),
  ]);

  /// Devuelve solo entradas aprobadas con todos los campos RF-11 completos.
  static List<WellnessTip> approvedTips([List<WellnessTip>? entries]) {
    final source = entries ?? rawEntries;
    return List<WellnessTip>.unmodifiable(
      source.where((tip) => tip.hasApprovedSource),
    );
  }

  /// Filtra entradas aprobadas por [category], o devuelve todas si es null.
  static List<WellnessTip> byCategory(
    WellnessCategory? category, {
    List<WellnessTip>? entries,
  }) {
    final approved = approvedTips(entries);
    if (category == null) return approved;
    return List<WellnessTip>.unmodifiable(
      approved.where((tip) => tip.category == category),
    );
  }

  /// Selecciona de forma determinista el consejo destacado para la fecha dada.
  ///
  /// Permite inyectar [clock] en pruebas y evita depender directamente de
  /// `DateTime.now()` sin posibilidad de sustitución.
  static WellnessTip? featuredTipForDate({
    DateTime? clock,
    List<WellnessTip>? entries,
  }) {
    final approved = approvedTips(entries);
    if (approved.isEmpty) return null;
    final target = clock ?? DateTime.now();
    // Usar UTC evita desfases de 23/25 horas en cambios de horario de verano.
    final epochDay = DateTime.utc(
      target.year,
      target.month,
      target.day,
    ).difference(DateTime.utc(2026, 1, 1)).inDays;
    final length = approved.length;
    final index = ((epochDay % length) + length) % length;
    return approved[index];
  }
}
