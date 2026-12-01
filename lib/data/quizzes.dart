import 'quiz.dart';

/// Вопросы викторины по id объекта (по 3 на здание).
/// Все вопросы построены на фактах из data/landmarks.dart.
/// Казахские тексты стоит дать на вычитку носителю языка.
List<QuizQuestion> quizFor(String landmarkId) => _quizzes[landmarkId] ?? const [];

const _quizzes = <String, List<QuizQuestion>>{
  'cathedral': [
    QuizQuestion(
      question: [
        'В каком году собор пережил сильное землетрясение?',
        'Собор қай жылы күшті жер сілкінісінен аман қалды?',
        'In which year did the cathedral survive a powerful earthquake?',
      ],
      options: [QuizOption.same('1887'), QuizOption.same('1911'), QuizOption.same('1927')],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Из какой древесины построен собор?',
        'Собор қандай ағаштан салынған?',
        'What wood was the cathedral built from?',
      ],
      options: [
        QuizOption(['Тянь-шанская ель', 'Тянь-Шань шыршасы', 'Tian Shan spruce']),
        QuizOption(['Дуб', 'Емен', 'Oak']),
        QuizOption(['Сосна', 'Қарағай', 'Pine']),
      ],
      correct: 0,
    ),
    QuizQuestion(
      question: [
        'Что верно про легенду «без единого гвоздя»?',
        '«Бірде-бір шегесіз» деген аңызға қатысты не дұрыс?',
        'What is true about the "no nails" legend?',
      ],
      options: [
        QuizOption([
          'Верно полностью: металла нет совсем',
          'Толық рас: металл мүлде жоқ',
          'Fully true: there is no metal at all',
        ]),
        QuizOption([
          'Неверно: собор собран целиком на гвоздях',
          'Дұрыс емес: собор толығымен шегемен жиналған',
          'False: the cathedral is assembled entirely with nails',
        ]),
        QuizOption([
          'Верно лишь отчасти: есть металлические связи',
          'Ішінара ғана рас: металл байланыстар бар',
          'Only partly true: there are metal ties',
        ]),
      ],
      correct: 2,
    ),
  ],
  'theatre': [
    QuizQuestion(
      question: [
        'Когда состоялся первый спектакль в новом здании театра?',
        'Театрдың жаңа ғимаратында алғашқы қойылым қашан өтті?',
        'When was the first performance in the theatre\'s new building?',
      ],
      options: [QuizOption.same('1934'), QuizOption.same('1941'), QuizOption.same('1945')],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Чьё имя носит театр?',
        'Театр кімнің есімімен аталады?',
        'Whose name does the theatre bear?',
      ],
      options: [
        QuizOption(['Ауэзова', 'Әуезов', 'Auezov']),
        QuizOption(['Жубанова', 'Жұбанов', 'Zhubanov']),
        QuizOption(['Абая', 'Абай', 'Abai']),
      ],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Какая опера 1944 года написана на либретто Мухтара Ауэзова?',
        '1944 жылғы қай опера Мұхтар Әуезовтің либреттосымен жазылған?',
        'Which 1944 opera has a libretto by Mukhtar Auezov?',
      ],
      options: [
        QuizOption(['«Абай»', '«Абай»', '"Abai"']),
        QuizOption(['«Кыз-Жибек»', '«Қыз Жібек»', '"Kyz-Zhibek"']),
        QuizOption(['«Ер Таргын»', '«Ер Тарғын»', '"Er Targyn"']),
      ],
      correct: 0,
    ),
  ],
  'circus': [
    QuizQuestion(
      question: [
        'На что похожа форма здания цирка?',
        'Цирк ғимаратының пішіні неге ұқсайды?',
        'What does the circus building\'s shape resemble?',
      ],
      options: [
        QuizOption(['На корабль', 'Кемеге', 'A ship']),
        QuizOption(['На юрту', 'Киіз үйге', 'A yurt']),
        QuizOption(['На гриб', 'Саңырауқұлаққа', 'A mushroom']),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Сколько зрителей вмещает зал цирка?',
        'Цирк залына қанша көрермен сияды?',
        'How many spectators does the circus hall seat?',
      ],
      options: [QuizOption.same('1 200'), QuizOption.same('3 500'), QuizOption.same('2 160')],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'В каком году открылось здание цирка?',
        'Цирк ғимараты қай жылы ашылды?',
        'In which year did the circus building open?',
      ],
      options: [QuizOption.same('1970'), QuizOption.same('1972'), QuizOption.same('1980')],
      correct: 1,
    ),
  ],
  'auezov_theatre': [
    QuizQuestion(
      question: [
        'Где в 1926 году открылся первый профессиональный казахский театр?',
        '1926 жылы алғашқы кәсіби қазақ театры қайда ашылды?',
        'Where did the first professional Kazakh theatre open in 1926?',
      ],
      options: [
        QuizOption(['В Алма-Ате', 'Алма-Атада', 'In Alma-Ata']),
        QuizOption(['В Семее', 'Семейде', 'In Semey']),
        QuizOption(['В Кызылорде', 'Қызылордада', 'In Kyzylorda']),
      ],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Сколько лет театру исполнилось в 2026 году?',
        '2026 жылы театрға неше жыл толды?',
        'How old did the theatre turn in 2026?',
      ],
      options: [QuizOption.same('75'), QuizOption.same('100'), QuizOption.same('90')],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Чей памятник стоит перед парадной лестницей театра?',
        'Театрдың салтанатты баспалдағының алдында кімнің ескерткіші тұр?',
        'Whose monument stands in front of the theatre\'s main staircase?',
      ],
      options: [
        QuizOption(['Мухтара Ауэзова', 'Мұхтар Әуезов', 'Mukhtar Auezov']),
        QuizOption(['Абая', 'Абай', 'Abai']),
        QuizOption(['Чокана Валиханова', 'Шоқан Уәлиханов', 'Shokan Walikhanov']),
      ],
      correct: 0,
    ),
  ],
  'central_museum': [
    QuizQuestion(
      question: [
        'В каком городе в 1831 году открыли «музеум», давший начало коллекции?',
        '1831 жылы жинақтың бастауына айналған «мұражай» қай қалада ашылды?',
        'In which city did the "museum" that started the collection open in 1831?',
      ],
      options: [
        QuizOption(['В Омске', 'Омбыда', 'In Omsk']),
        QuizOption(['В Оренбурге', 'Орынборда', 'In Orenburg']),
        QuizOption(['В Ташкенте', 'Ташкентте', 'In Tashkent']),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Какое здание стало первым домом музея в Алматы?',
        'Мұражайдың Алматыдағы алғашқы үйі қай ғимарат болды?',
        'Which building was the museum\'s first home in Almaty?',
      ],
      options: [
        QuizOption(['Театр оперы и балета', 'Опера және балет театры', 'The Opera and Ballet Theatre']),
        QuizOption(['Дворец Республики', 'Республика сарайы', 'The Palace of the Republic']),
        QuizOption(['Вознесенский собор', 'Вознесенский собор', 'The Ascension Cathedral']),
      ],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'В каком году построено нынешнее здание музея?',
        'Мұражайдың қазіргі ғимараты қай жылы салынды?',
        'In which year was the museum\'s present building completed?',
      ],
      options: [QuizOption.same('1965'), QuizOption.same('1985'), QuizOption.same('2000')],
      correct: 1,
    ),
  ],
  'hotel_kazakhstan': [
    QuizQuestion(
      question: [
        'Сколько этажей в гостинице «Казахстан»?',
        '«Қазақстан» қонақ үйінде неше қабат бар?',
        'How many floors does Hotel Kazakhstan have?',
      ],
      options: [QuizOption.same('16'), QuizOption.same('26'), QuizOption.same('36')],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Что венчает вершину гостиницы?',
        'Қонақ үйдің төбесін не әшекейлейді?',
        'What crowns the top of the hotel?',
      ],
      options: [
        QuizOption(['Шпиль', 'Шпиль', 'A spire']),
        QuizOption(['Золотая «корона»', 'Алтын «тәж»', 'A golden "crown"']),
        QuizOption(['Купол', 'Күмбез', 'A dome']),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'На какую силу землетрясения строители рассчитывали здание?',
        'Құрылысшылар ғимаратты жер сілкінісінің қандай күшіне есептеді?',
        'What earthquake intensity did the builders design the hotel for?',
      ],
      options: [
        QuizOption(['5–6 баллов', '5–6 балл', '5–6 points']),
        QuizOption(['3 балла', '3 балл', '3 points']),
        QuizOption(['9–10 баллов', '9–10 балл', '9–10 points']),
      ],
      correct: 2,
    ),
  ],
  'kok_tobe_tower': [
    QuizQuestion(
      question: [
        'Из какого материала построена башня?',
        'Мұнара қандай материалдан салынған?',
        'What is the tower made of?',
      ],
      options: [
        QuizOption(['Из бетона', 'Бетоннан', 'Concrete']),
        QuizOption(['Из стали', 'Болаттан', 'Steel']),
        QuizOption(['Из кирпича', 'Кірпіштен', 'Brick']),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'На какой высоте находится верхняя смотровая площадка?',
        'Жоғарғы шолу алаңы қандай биіктікте орналасқан?',
        'At what height is the upper observation deck?',
      ],
      options: [
        QuizOption(['371 м', '371 м', '371 m']),
        QuizOption(['100 м', '100 м', '100 m']),
        QuizOption(['252 м', '252 м', '252 m']),
      ],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Запуск какого корабля отмечает мозаика на стене башни?',
        'Мұнара қабырғасындағы мозаика қай кеменің ұшырылуына арналған?',
        'Whose launch does the mosaic on the tower wall mark?',
      ],
      options: [
        QuizOption(['«Союз Т-12»', '«Союз Т-12»', 'Soyuz T-12']),
        QuizOption(['«Восток-1»', '«Восток-1»', 'Vostok 1']),
        QuizOption(['«Аполлон-11»', '«Аполлон-11»', 'Apollo 11']),
      ],
      correct: 0,
    ),
  ],
  'republic_palace': [
    QuizQuestion(
      question: [
        'К какому юбилею приурочили открытие Дворца?',
        'Сарайдың ашылуы қандай мерейтойға сәйкес келтірілді?',
        'Which anniversary was the opening timed to?',
      ],
      options: [
        QuizOption([
          '50-летию Октябрьской революции',
          'Қазан революциясының 50 жылдығына',
          'The 50th anniversary of the October Revolution',
        ]),
        QuizOption([
          '100-летию со дня рождения Ленина',
          'Лениннің туғанына 100 жыл толуына',
          'The 100th anniversary of Lenin\'s birth',
        ]),
        QuizOption([
          '100-летию Алматы',
          'Алматының 100 жылдығына',
          'The 100th anniversary of Almaty',
        ]),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Сколько мест в главном зале Дворца?',
        'Сарайдың үлкен залында қанша орын бар?',
        'How many seats are in the palace\'s main hall?',
      ],
      options: [QuizOption.same('1 200'), QuizOption.same('5 000'), QuizOption.same('2 567')],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Как официально называли здание, пока шло строительство?',
        'Құрылыс кезінде ғимарат ресми түрде қалай аталды?',
        'What was the building officially called during construction?',
      ],
      options: [
        QuizOption(['«Дом Советов»', '«Кеңестер үйі»', '"House of Soviets"']),
        QuizOption(['«Дворец съездов»', '«Съездер сарайы»', '"Palace of Congresses"']),
        QuizOption([
          '«Культурный клуб Каспотребсоюза»',
          '«Каспотребсоюздың мәдениет клубы»',
          '"Kaspotrebsoyuz Culture Club"',
        ]),
      ],
      correct: 2,
    ),
  ],
  'sats_theatre': [
    QuizQuestion(
      question: [
        'Кто возглавил театральных деятелей, основавших театр в Алма-Ате?',
        'Алма-Атада театр құрған театр қайраткерлерін кім бастады?',
        'Who led the theatre figures who founded the theatre in Alma-Ata?',
      ],
      options: [
        QuizOption(['Майя Плисецкая', 'Майя Плисецкая', 'Maya Plisetskaya']),
        QuizOption(['Наталия Сац', 'Наталия Сац', 'Natalya Sats']),
        QuizOption(['Ольга Книппер', 'Ольга Книппер', 'Olga Knipper']),
      ],
      correct: 1,
    ),
    QuizQuestion(
      question: [
        'Каким спектаклем театр открыл первый сезон в 1945 году?',
        '1945 жылы театр алғашқы маусымын қандай қойылыммен ашты?',
        'Which production opened the theatre\'s first season in 1945?',
      ],
      options: [
        QuizOption(['«Золотой ключик»', '«Золотой ключик»', '"The Golden Key"']),
        QuizOption(['«Щелкунчик»', '«Щелкунчик»', '"The Nutcracker"']),
        QuizOption(['«Красная шапочка»', '«Красная шапочка»', '"Little Red Riding Hood"']),
      ],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Чем знаменито здание театра?',
        'Театр ғимараты немен танымал?',
        'What is the theatre building known for?',
      ],
      options: [
        QuizOption(['Мозаичными панно', 'Мозаикалық панно', 'Its mosaic panels']),
        QuizOption(['Золотым куполом', 'Алтын күмбезбен', 'A golden dome']),
        QuizOption(['Стеклянной башней', 'Шыны мұнарамен', 'A glass tower']),
      ],
      correct: 0,
    ),
  ],
  'schoolchildren_palace': [
    QuizQuestion(
      question: [
        'Из скольких павильонов состоит здание Дворца школьников?',
        'Мектеп оқушылары сарайының ғимараты неше павильоннан тұрады?',
        'How many pavilions make up the Palace of Schoolchildren?',
      ],
      options: [QuizOption.same('6'), QuizOption.same('20'), QuizOption.same('12')],
      correct: 2,
    ),
    QuizQuestion(
      question: [
        'Каков диаметр купола над праздничным залом?',
        'Мерекелік залдың күмбезінің диаметрі қанша?',
        'What is the diameter of the dome over the festive hall?',
      ],
      options: [
        QuizOption(['21 м', '21 м', '21 m']),
        QuizOption(['11 м', '11 м', '11 m']),
        QuizOption(['40 м', '40 м', '40 m']),
      ],
      correct: 0,
    ),
    QuizQuestion(
      question: [
        'Какие материалы использовали при строительстве?',
        'Құрылыста қандай материалдар қолданылды?',
        'Which materials were used in construction?',
      ],
      options: [
        QuizOption(['Только импортные', 'Тек импорттық', 'Only imported ones']),
        QuizOption(['Только местные', 'Тек жергілікті', 'Only local ones']),
        QuizOption(['Только металл', 'Тек металл', 'Only metal']),
      ],
      correct: 1,
    ),
  ],
};