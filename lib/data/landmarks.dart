import 'landmark.dart';

/// Все объекты приложения.
///
/// Координаты, годы, факты и события сверены по открытым источникам
/// (Wikipedia, Structurae, gov.kz, Kazinform, Tengrinews, sxodim и др.).
/// Казахские тексты стоит дать на вычитку носителю языка.
/// Каждый факт: [ru, kk, en]. Каждое событие: HistoryEvent(год, [ru, kk, en]).
const landmarks = <Landmark>[
  // ───────────────────────── Вознесенский собор ─────────────────────────
  Landmark(
    id: 'cathedral',
    names: ['Вознесенский собор', 'Вознесение кафедралы', 'Ascension Cathedral'],
    descriptions: [
      'Деревянный собор в парке имени 28 гвардейцев-панфиловцев. Построен в 1904–1907 годах по проекту А. Зенкова.',
      '28 панфиловшылар саябағындағы ағаш собор. 1904–1907 жылдары А. Зенков жобасы бойынша салынған.',
      'A wooden cathedral in the Park of 28 Panfilov Guardsmen, built in 1904–1907 to a design by A. Zenkov.',
    ],
    year: '1907',
    avatar: 'assets/avatar/ascension_cathedral.png',
    model: 'assets/3D_models/voznesenskiy_sobor.glb',
    lat: 43.2588,
    lng: 76.9567,
    hasThenNow: true,
    facts: [
      [
        'Легенда «без единого гвоздя» верна лишь отчасти: ствол колокольни и барабаны куполов прошиты металлическими связями.',
        '«Бірде-бір шегесіз» салынған деген аңыз ішінара ғана рас: қоңырау мұнарасының діңі мен күмбез барабандары металл байланыстармен бекітілген.',
        'The "not a single nail" legend is only partly true: the bell tower trunk and the dome drums are pinned with metal ties.',
      ],
      [
        'Конструкцию называли «антисейсмической корзиной»: брёвна скреплены подвижными скобами, поэтому здание могло «качаться» при толчках.',
        'Құрылысты «сейсмотөзімді себет» деп атаған: бөренелер жылжымалы қапсырмалармен бекітілген, сондықтан ғимарат жер сілкінісі кезінде «тербеле» алған.',
        'The structure was called a "seismic basket": the logs are joined with movable brackets, so the building could sway during tremors.',
      ],
      [
        'Высота собора около 54 метров, это один из самых высоких деревянных храмов мира.',
        'Соборның биіктігі шамамен 54 метр, ол әлемдегі ең биік ағаш храмдардың бірі.',
        'The cathedral is about 54 metres tall, one of the tallest wooden churches in the world.',
      ],
      [
        'Храм построен из древесины тянь-шанской ели.',
        'Храм Тянь-Шань шыршасының ағашынан салынған.',
        'It was built from Tian Shan spruce.',
      ],
    ],
    events: [
      HistoryEvent('1904–1907', [
        'Строительство собора по проекту архитектора Андрея Зенкова.',
        'Сәулетші Андрей Зенков жобасы бойынша соборды салу.',
        'The cathedral is built to a design by architect Andrey Zenkov.',
      ]),
      HistoryEvent('1911', [
        'Сильное землетрясение повреждает многие здания города, собор выстаивает.',
        'Күшті жер сілкінісі қаладағы көптеген ғимаратты зақымдайды, ал собор тұрып қалады.',
        'A powerful earthquake damages many buildings in the city; the cathedral survives.',
      ]),
      HistoryEvent('1927', [
        'Собор закрывают: в здании размещаются учреждения и музей.',
        'Собор жабылады: ғимаратта мекемелер мен мұражай орналасады.',
        'The cathedral is closed; offices and a museum move into the building.',
      ]),
      HistoryEvent('1990-е', [
        'Собор возвращают верующим, возобновляются богослужения.',
        'Собор сенушілерге қайтарылады, құдайға құлшылық қайта басталады.',
        'The cathedral is returned to believers and services resume.',
      ]),
      HistoryEvent('2017–2020', [
        'Масштабная реставрация: от крестов до фундамента.',
        'Ауқымды қалпына келтіру: крестерден іргетасқа дейін.',
        'A large-scale restoration, from the crosses to the foundation.',
      ]),
    ],
  ),

  // ───────────────────────── Театр оперы и балета имени Абая ─────────────────────────
  Landmark(
    id: 'theatre',
    names: ['Театр имени Абая', 'Абай театры', 'Abay Opera Theatre'],
    descriptions: [
      'Историческое здание оперного театра Алматы, открытое в 1941 году.',
      'Алматының тарихи опера театры, 1941 жылы ашылған.',
      'Historic opera theatre in Almaty, opened in 1941.',
    ],
    year: '1941',
    avatar: 'assets/avatar/abay_theatre.png',
    model: 'assets/3D_models/abay_theatre.glb',
    lat: 43.2494,
    lng: 76.9458,
    facts: [
      [
        '13 января 1934 года состоялся первый публичный показ музыкальной комедии «Айман–Шолпан». Эту дату считают днём рождения казахского музыкального театра.',
        '1934 жылғы 13 қаңтарда «Айман–Шолпан» музыкалық комедиясының алғашқы көпшілік қойылымы өтті. Бұл күн қазақ музыкалық театрының туған күні болып саналады.',
        'On 13 January 1934 the musical comedy "Aiman–Sholpan" was shown to the public for the first time. This date is considered the birthday of Kazakh musical theatre.',
      ],
      [
        'Стиль здания сочетает сталинский ампир, итальянский классицизм и национальные казахские мотивы.',
        'Ғимарат стилі сталиндік ампирді, итальяндық классицизмді және ұлттық қазақ ою-өрнектерін ұштастырады.',
        'The style blends Stalinist Empire, Italian classicism and Kazakh national motifs.',
      ],
      [
        'В 1944 году появилась казахская опера «Абай» Ахмета Жубанова и Латифа Хамиди на либретто Мухтара Ауэзова.',
        '1944 жылы Ахмет Жұбанов пен Латиф Хамидидің Мұхтар Әуезов либреттосымен жазылған «Абай» қазақ операсы дүниеге келді.',
        'In 1944 the Kazakh opera "Abai" by Akhmet Zhubanov and Latif Hamidi, with a libretto by Mukhtar Auezov, was created.',
      ],
      [
        'Театр расположен в «Золотом квадрате» Алматы, где в прошлом жила городская элита.',
        'Театр Алматының «Алтын шаршысында» орналасқан: бір кездері мұнда қала элитасы тұрған.',
        'The theatre stands in Almaty\'s "Golden Square", where the city\'s elite once lived.',
      ],
    ],
    events: [
      HistoryEvent('1933', [
        'Основана музыкальная студия, из которой вырастет театр.',
        'Театрдың негізіне айналған музыка студиясы құрылады.',
        'A music studio is founded, which grows into the theatre.',
      ]),
      HistoryEvent('1936', [
        'Начинается строительство нового здания.',
        'Жаңа ғимараттың құрылысы басталады.',
        'Construction of the new building begins.',
      ]),
      HistoryEvent('1941', [
        '7 ноября в новом здании проходит первый спектакль.',
        '7 қарашада жаңа ғимаратта алғашқы қойылым өтеді.',
        'On 7 November the first performance takes place in the new building.',
      ]),
      HistoryEvent('1945', [
        'Театру присваивают имя Абая к 100-летию поэта.',
        'Ақынның 100 жылдығына орай театрға Абай есімі беріледі.',
        'The theatre is named after Abai for the poet\'s 100th anniversary.',
      ]),
      HistoryEvent('2020', [
        'Указом президента театру присвоен национальный статус.',
        'Президент жарлығымен театрға ұлттық мәртебе беріледі.',
        'A presidential decree gives the theatre national status.',
      ]),
    ],
  ),

  // ───────────────────────── Казахский государственный цирк ─────────────────────────
  Landmark(
    id: 'circus',
    names: ['Казахский государственный цирк', 'Қазақ мемлекеттік цирки', 'Kazakh State Circus'],
    descriptions: [
      'Здание цирка открыто в 1972 году, его форма напоминает юрту. Авторы проекта: В. Кацев и И. Слонов. Памятник архитектуры местного значения.',
      'Цирк ғимараты 1972 жылы ашылды, пішіні киіз үйді еске салады. Жоба авторлары: В. Кацев пен И. Слонов.',
      'The circus building opened in 1972 and its shape recalls a yurt. Architects: V. Katsev and I. Slonov.',
    ],
    year: '1972',
    avatar: 'assets/avatar/almaty_circus.png',
    model: 'assets/3D_models/almaty_circus.glb',
    lat: 43.2389,
    lng: 76.9172,
    facts: [
      [
        'Форма здания напоминает юрту, а гиперболический купол сделал цирк узнаваемым символом города.',
        'Ғимарат пішіні киіз үйді еске салады, ал гиперболалық күмбез цирк ғимаратын қаланың танымал символына айналдырды.',
        'The building resembles a yurt, and its hyperbolic dome made the circus a recognisable symbol of the city.',
      ],
      [
        'Зал рассчитан на 2 160 зрителей.',
        'Залдың сыйымдылығы 2 160 көрермен.',
        'The hall seats 2,160 spectators.',
      ],
      [
        'Цирк построен по инициативе Динмухамеда Кунаева. Архитектор Владимир Кацев специально переехал в Алма-Ату из Украины.',
        'Цирк Динмұхамед Қонаевтың бастамасымен салынды. Сәулетші Владимир Кацев осы жоба үшін Украинадан Алматыға көшіп келген.',
        'The circus was built on the initiative of Dinmukhamed Kunayev. Architect Vladimir Katsev moved to Almaty from Ukraine specially for the project.',
      ],
      [
        'Казахстанский цирк славится школой джигитовки: наездники выполняют трюки на скаку.',
        'Қазақстан цирки джигитовка мектебімен танымал: шабандоздар шауып келе жатып трюк орындайды.',
        'The Kazakh circus is famous for its trick-riding school, where riders perform stunts at full gallop.',
      ],
    ],
    events: [
      HistoryEvent('1970', [
        '24 июля в Саратове показана первая казахская цирковая программа «Медео».',
        '24 шілдеде Саратовта алғашқы қазақ цирк бағдарламасы «Медеу» көрсетіледі.',
        'On 24 July the first Kazakh circus programme, "Medeo", is shown in Saratov.',
      ]),
      HistoryEvent('1970–1972', [
        'У артистов нет своего здания: два года они выступают на манежах цирков СССР.',
        'Артистердің өз ғимараты болмайды: екі жыл бойы КСРО цирктерінің манежінде өнер көрсетеді.',
        'The artists have no building of their own and spend two years performing in circuses across the USSR.',
      ]),
      HistoryEvent('1972', [
        '10 июня официально открывается здание цирка в Алма-Ате.',
        '10 маусымда Алма-Атада цирк ғимараты ресми түрде ашылады.',
        'On 10 June the circus building in Alma-Ata officially opens.',
      ]),
      HistoryEvent('1980', [
        'Коллективу присвоено звание «Заслуженный коллектив Казахской ССР».',
        'Ұжымға «Қазақ КСР-інің еңбегі сіңген ұжымы» атағы берілді.',
        'The company is named an Honoured Collective of the Kazakh SSR.',
      ]),
    ],
  ),

  // ───────────────────────── Театр имени М. Ауэзова ─────────────────────────
  Landmark(
    id: 'auezov_theatre',
    names: ['Театр имени М. Ауэзова', 'М. Әуезов атындағы театр', 'Auezov Drama Theatre'],
    descriptions: [
      'Казахский драматический театр на проспекте Абая. Здание построено по проекту О. Баймурзаева и А. Кайнарбаева, труппа переехала в него в начале 1980-х.',
      'Абай даңғылындағы қазақ драма театры. Ғимарат О. Баймұрзаев пен А. Қайнарбаев жобасы бойынша салынған, труппа 1980-жылдардың басында көшті.',
      'The Kazakh drama theatre on Abay Avenue. Designed by O. Baymurzayev and A. Kaynarbayev; the company moved in during the early 1980s.',
    ],
    year: '1980',
    avatar: 'assets/avatar/auezov_theatre.png',
    model: 'assets/3D_models/auezov_theatre.glb',
    lat: 43.2414,
    lng: 76.9178,
    facts: [
      [
        'Это первый профессиональный театр казахов: он открылся 13 января 1926 года в Кызылорде отрывком из пьесы Мухтара Ауэзова «Енлик–Кебек».',
        'Бұл қазақтың алғашқы кәсіби театры: 1926 жылғы 13 қаңтарда Қызылордада Мұхтар Әуезовтің «Еңлік–Кебек» пьесасының үзіндісімен ашылды.',
        'This is the first professional Kazakh theatre: it opened on 13 January 1926 in Kyzylorda with an excerpt from Mukhtar Auezov\'s "Enlik–Kebek".',
      ],
      [
        'Перед парадной лестницей стоит бронзовый памятник Мухтару Ауэзову, установленный в 1980 году.',
        'Салтанатты баспалдақтың алдында 1980 жылы орнатылған Мұхтар Әуезовтің қола ескерткіші тұр.',
        'A bronze monument to Mukhtar Auezov, installed in 1980, stands in front of the main staircase.',
      ],
      [
        'Здание построено специально для казахского драматического театра по проекту О. Баймурзаева, А. Кайнарбаева и М. Жаксылыкова.',
        'Ғимарат қазақ драма театры үшін арнайы О. Баймұрзаев, А. Қайнарбаев және М. Жақсылықов жобасы бойынша салынған.',
        'The building was designed specially for the Kazakh drama theatre by O. Baymurzayev, A. Kaynarbayev and M. Zhaksylykov.',
      ],
      [
        'В январе 2026 года театр отметил 100-летие.',
        '2026 жылғы қаңтарда театр 100 жылдығын атап өтті.',
        'The theatre marked its 100th anniversary in January 2026.',
      ],
    ],
    events: [
      HistoryEvent('1926', [
        '13 января в Кызылорде открывается первый профессиональный казахский театр.',
        '13 қаңтарда Қызылордада алғашқы кәсіби қазақ театры ашылады.',
        'On 13 January the first professional Kazakh theatre opens in Kyzylorda.',
      ]),
      HistoryEvent('1929', [
        'Вместе со столицей труппа переезжает в Алма-Ату.',
        'Астанамен бірге труппа Алма-Атаға көшеді.',
        'Together with the capital, the company moves to Alma-Ata.',
      ]),
      HistoryEvent('1937', [
        'Театру присвоено звание академического.',
        'Театрға академиялық атақ беріледі.',
        'The theatre receives academic status.',
      ]),
      HistoryEvent('1961', [
        'Театру присвоено имя Мухтара Ауэзова.',
        'Театрға Мұхтар Әуезовтің есімі беріледі.',
        'The theatre is named after Mukhtar Auezov.',
      ]),
      HistoryEvent('1980–1982', [
        'Театр переезжает в новое здание на проспекте Абая.',
        'Театр Абай даңғылындағы жаңа ғимаратқа көшеді.',
        'The theatre moves into the new building on Abay Avenue.',
      ]),
    ],
  ),

  // ───────────────────────── Центральный государственный музей ─────────────────────────
  Landmark(
    id: 'central_museum',
    names: [
      'Центральный государственный музей',
      'Орталық мемлекеттік музей',
      'Central State Museum',
    ],
    descriptions: [
      'Современное здание музея строилось в 1978–1985 годах. До этого музей располагался в Вознесенском соборе.',
      'Музейдің қазіргі ғимараты 1978–1985 жылдары салынды. Бұған дейін музей Вознесенский соборында орналасқан.',
      'The museum\'s current building was constructed in 1978–1985. Before that the museum was housed in the Ascension Cathedral.',
    ],
    year: '1985',
    avatar: 'assets/avatar/central_museum.png',
    model: 'assets/3D_models/central_state_museum_almaty.glb',
    lat: 43.2358,
    lng: 76.9508,
    facts: [
      [
        'История коллекции начинается в Оренбурге: 1 апреля 1831 года при Неплюевском военном училище открыли «музеум».',
        'Жинақтың тарихы Орынборда басталады: 1831 жылы 1 сәуірде Неплюев әскери училищесінде «мұражай» ашылды.',
        'The collection began in Orenburg: on 1 April 1831 a "museum" opened at the Neplyuev military school.',
      ],
      [
        'Первым домом музея в Алматы стал Вознесенский собор.',
        'Мұражайдың Алматыдағы алғашқы үйі Вознесенский собор болды.',
        'The museum\'s first home in Almaty was the Ascension Cathedral.',
      ],
      [
        'Нынешнее здание построено по проекту Ю. Ратушного, З. Мустафиной и Б. Рзагалиева: три этажа и около 17,5 тысяч квадратных метров.',
        'Қазіргі ғимарат Ю. Ратушный, З. Мұстафина және Б. Рзағалиев жобасы бойынша салынған: үш қабат, көлемі шамамен 17,5 мың шаршы метр.',
        'The present building was designed by Yu. Ratushny, Z. Mustafina and B. Rzagaliev: three floors and about 17,500 square metres.',
      ],
      [
        'В комплексе работает крупнейший в Казахстане реставрационный центр.',
        'Кешенде Қазақстандағы ең ірі реставрация орталығы жұмыс істейді.',
        'The complex houses the largest restoration centre in Kazakhstan.',
      ],
    ],
    events: [
      HistoryEvent('1831', [
        'В Оренбурге открывается «музеум» — исток будущей коллекции.',
        'Орынборда «мұражай» ашылады: болашақ жинақтың бастауы.',
        'A "museum" opens in Orenburg, the origin of the future collection.',
      ]),
      HistoryEvent('1931', [
        'Музей открывается в здании бывшего Вознесенского собора.',
        'Мұражай бұрынғы Вознесенский собор ғимаратында ашылады.',
        'The museum opens in the former Ascension Cathedral.',
      ]),
      HistoryEvent('1978–1985', [
        'Строительство нового здания музея.',
        'Мұражайдың жаңа ғимаратының құрылысы.',
        'Construction of the new museum building.',
      ]),
      HistoryEvent('1985', [
        'Музей переезжает в новое здание в микрорайоне Самал-1.',
        'Мұражай Самал-1 шағынауданындағы жаңа ғимаратқа көшеді.',
        'The museum moves into the new building in the Samal-1 district.',
      ]),
    ],
  ),

  // ───────────────────────── Гостиница «Казахстан» ─────────────────────────
  Landmark(
    id: 'hotel_kazakhstan',
    names: ['Гостиница «Казахстан»', '«Қазақстан» қонақ үйі', 'Hotel Kazakhstan'],
    descriptions: [
      'Высотка около 100 метров, открыта в 1977 году. Одно из первых высотных зданий в СССР, спроектированных для зоны 9-балльной сейсмичности.',
      'Биіктігі шамамен 100 метр, 1977 жылы ашылған. 9 балдық сейсмикалық аймаққа арнап жобаланған КСРО-дағы алғашқы зәулім ғимараттардың бірі.',
      'A roughly 100 m high-rise opened in 1977, one of the first in the USSR designed for a nine-point seismic zone.',
    ],
    year: '1977',
    avatar: 'assets/avatar/hotel_kazakhstan.png',
    model: 'assets/3D_models/hotel_kazakhstan.glb',
    lat: 43.2444,
    lng: 76.9574,
    facts: [
      [
        'Высота гостиницы 102 метра, 26 этажей.',
        'Қонақ үйдің биіктігі 102 метр, 26 қабат.',
        'The hotel is 102 metres tall with 26 floors.',
      ],
      [
        'Здание проектировали с расчётом на землетрясения: строители уверяли, что оно выдержит 9–10 баллов.',
        'Ғимарат жер сілкінісін ескере отырып жобаланды: құрылысшылар ол 9–10 балға төтеп береді деп сенімді болған.',
        'It was designed for earthquakes: the builders said it could withstand an intensity of 9–10 points.',
      ],
      [
        'После завершения строительства здание проверили на прочность, и оно устояло.',
        'Құрылыс аяқталған соң ғимарат беріктікке тексерілді және төтеп берді.',
        'After construction the building was tested for strength and held up.',
      ],
      [
        'Вершину венчает золотая «корона», один из символов города. Здание признано памятником архитектуры.',
        'Төбесін алтын «тәж» әшекейлейді, ол қаланың символдарының бірі. Ғимарат сәулет ескерткіші болып танылған.',
        'A golden "crown" tops the building and has become a symbol of the city. It is recognised as an architectural monument.',
      ],
    ],
    events: [
      HistoryEvent('1975', [
        'Начинается строительство гостиницы.',
        'Қонақ үйдің құрылысы басталады.',
        'Construction of the hotel begins.',
      ]),
      HistoryEvent('1977', [
        'Гостиница «Казахстан» открывается.',
        '«Қазақстан» қонақ үйі ашылады.',
        'Hotel Kazakhstan opens.',
      ]),
    ],
  ),

  // ───────────────────────── Телебашня «Кок-Тобе» ─────────────────────────
  Landmark(
    id: 'kok_tobe_tower',
    names: ['Телебашня «Кок-Тобе»', '«Көктөбе» телемұнарасы', 'Kok Tobe TV Tower'],
    descriptions: [
      'Стальная телебашня высотой 371,5 метра. Строилась в 1975–1983 годах на склоне горы Кок-Тобе.',
      'Биіктігі 371,5 метр болат телемұнара. 1975–1983 жылдары Көктөбе тауының баурайында салынды.',
      'A 371.5 m steel television tower built in 1975–1983 on the slope of Kok Tobe hill.',
    ],
    year: '1983',
    avatar: 'assets/avatar/kok_tobe_tower.png',
    model: 'assets/3D_models/kok_tobe_tv_tower.glb',
    lat: 43.2289,
    lng: 76.9761,
    facts: [
      [
        'В отличие от большинства телебашен, эта башня стальная, а не бетонная.',
        'Көптеген теледидар мұнарасынан өзгеше, бұл мұнара бетоннан емес, болаттан жасалған.',
        'Unlike most TV towers, it is made of steel rather than concrete.',
      ],
      [
        'Вес сооружения около 7 тысяч тонн.',
        'Құрылыстың салмағы шамамен 7 мың тонна.',
        'The structure weighs about 7,000 tonnes.',
      ],
      [
        'Кольцевые смотровые площадки находятся на высоте 146 и 252 метров.',
        'Сақина тәрізді шолу алаңдары 146 және 252 метр биіктікте орналасқан.',
        'Ring-shaped observation decks sit at 146 and 252 metres.',
      ],
      [
        'На северо-западной стене есть мозаика размером 20 на 8 метров в честь запуска корабля «Союз Т-12».',
        'Солтүстік-батыс қабырғада «Союз Т-12» кемесінің ұшырылуына арналған 20×8 метрлік мозаика бар.',
        'A 20 by 8 metre mosaic on the north-west wall marks the launch of the Soyuz T-12 spacecraft.',
      ],
      [
        'Один из отвергнутых проектов предполагал башню на двух опорах, похожую на гигантское насекомое.',
        'Қабылданбаған жобалардың бірі алып жәндікке ұқсайтын екі тіректі мұнара болған.',
        'One rejected design was a two-legged tower that looked like a giant insect.',
      ],
    ],
    events: [
      HistoryEvent('1973', [
        'Объявлен конкурс на проект телебашни.',
        'Теледидар мұнарасының жобасына байқау жарияланады.',
        'A competition for the tower design is announced.',
      ]),
      HistoryEvent('1975', [
        'Начинается строительство на склоне горы Кок-Тобе.',
        'Көктөбе тауының баурайында құрылыс басталады.',
        'Construction begins on the slope of Kok Tobe hill.',
      ]),
      HistoryEvent('1983', [
        'Строительство завершено.',
        'Құрылыс аяқталады.',
        'Construction is completed.',
      ]),
      HistoryEvent('1984', [
        '1 июня башня вводится в эксплуатацию. Стоимость проекта 600 миллионов советских рублей.',
        '1 маусымда мұнара пайдалануға беріледі. Жобаның құны 600 миллион кеңестік рубль.',
        'On 1 June the tower enters service. The project cost 600 million Soviet roubles.',
      ]),
    ],
  ),

  // ───────────────────────── Дворец Республики ─────────────────────────
  Landmark(
    id: 'republic_palace',
    names: ['Дворец Республики', 'Республика сарайы', 'Palace of the Republic'],
    descriptions: [
      'Концертный зал на проспекте Достык, открыт в 1970 году как Дворец культуры имени Ленина. Форма «парящего шатра» отсылает к национальным мотивам.',
      'Достық даңғылындағы концерт залы, 1970 жылы Ленин атындағы мәдениет сарайы ретінде ашылған. «Қалықтаған шатыр» пішіні ұлттық мотивтерге меңзейді.',
      'A concert hall on Dostyk Avenue, opened in 1970 as the Lenin Palace of Culture. Its "floating tent" shape refers to national motifs.',
    ],
    year: '1970',
    avatar: 'assets/avatar/republic_palace.png',
    model: 'assets/3D_models/republic_palace.glb',
    lat: 43.2432,
    lng: 76.9596,
    facts: [
      [
        'Пока шло строительство, здание официально называли «Культурным клубом Каспотребсоюза»: на постройку концертных зданий действовали ограничения.',
        'Құрылыс жүріп жатқанда ғимарат ресми түрде «Каспотребсоюздың мәдениет клубы» деп аталды: концерт ғимараттарын салуға шектеу болған.',
        'During construction the building was officially called the "Kaspotrebsoyuz Culture Club" because concert buildings were restricted.',
      ],
      [
        'Форма «парящего шатра» отсылает к национальным мотивам.',
        '«Қалықтаған шатыр» пішіні ұлттық мотивтерге меңзейді.',
        'The "floating tent" shape refers to national motifs.',
      ],
      [
        'Главный зал вмещает 2 567 зрителей, малый 200.',
        'Үлкен залға 2 567 көрермен, шағын залға 200 көрермен сияды.',
        'The main hall seats 2,567 and the small hall 200.',
      ],
      [
        'Здесь выступали Лучано Паваротти и Мстислав Ростропович.',
        'Мұнда Лучано Паваротти мен Мстислав Ростропович өнер көрсеткен.',
        'Luciano Pavarotti and Mstislav Rostropovich performed here.',
      ],
      [
        'Архитекторы Дворца получили Государственную премию СССР в 1971 году.',
        'Сарайдың сәулетшілері 1971 жылы КСРО Мемлекеттік сыйлығын алды.',
        'The palace\'s architects received the USSR State Prize in 1971.',
      ],
    ],
    events: [
      HistoryEvent('1970', [
        'К 100-летию со дня рождения Ленина открывается Дворец культуры имени Ленина.',
        'Лениннің туғанына 100 жыл толуына орай Ленин атындағы мәдениет сарайы ашылады.',
        'Lenin Palace of Culture opens for the 100th anniversary of Lenin\'s birth.',
      ]),
      HistoryEvent('1971', [
        'Авторам проекта присуждена Государственная премия СССР.',
        'Жоба авторларына КСРО Мемлекеттік сыйлығы берілді.',
        'The designers are awarded the USSR State Prize.',
      ]),
      HistoryEvent('1991', [
        'Дворец получает название «Дворец Республики».',
        'Сарай «Республика сарайы» деп аталады.',
        'The building is renamed the Palace of the Republic.',
      ]),
    ],
  ),

  // ───────────────────────── Театр имени Н. Сац ─────────────────────────
  Landmark(
    id: 'sats_theatre',
    names: ['Театр имени Н. Сац', 'Н. Сац атындағы театр', 'Natalya Sats Theatre'],
    descriptions: [
      'Русский театр для детей и юношества, основан в 1945 году. Здание 1981 года известно мозаичными панно на фасаде.',
      'Балалар мен жасөспірімдерге арналған орыс театры, 1945 жылы құрылған. 1981 жылғы ғимарат қасбетіндегі мозаикалық панно арқылы танымал.',
      'A Russian-language theatre for children and youth, founded in 1945. The 1981 building is known for the mosaic panels on its facade.',
    ],
    year: '1981',
    avatar: 'assets/avatar/sats_theatre.png',
    model: 'assets/3D_models/sats_theatre.glb',
    lat: 43.2214,
    lng: 76.8678,
    facts: [
      [
        'Театр основали эвакуированные в Алма-Ату театральные деятели во главе с Натальей Сац и Виктором Розовым.',
        'Театрды Алма-Атаға эвакуацияланған театр қайраткерлері Наталия Сац пен Виктор Розов бастап құрды.',
        'The theatre was founded by theatre figures evacuated to Alma-Ata, led by Natalya Sats and Viktor Rozov.',
      ],
      [
        'В 1921 году Наталия Сац создала в Москве театр для детей, будущий РАМТ.',
        '1921 жылы Наталия Сац Мәскеуде балаларға арналған театр құрды, ол кейін РАМТ болды.',
        'In 1921 Natalya Sats founded a children\'s theatre in Moscow, the future RAMT.',
      ],
      [
        'На массивном козырьке и в холле здания находятся мозаичные панно Юрия Функоринео и Владимира Твердохлебова.',
        'Ғимараттың үлкен қалқанында және холлында Юрий Функоринео мен Владимир Твердохлебовтың мозаикалық панносы бар.',
        'Mosaic panels by Yuri Funkorineo and Vladimir Tverdokhlebov decorate the large canopy and the foyer.',
      ],
      [
        'Здание 1981 года является памятником истории и культуры местного значения.',
        '1981 жылғы ғимарат жергілікті маңызы бар тарих және мәдениет ескерткіші болып табылады.',
        'The 1981 building is a monument of history and culture of local significance.',
      ],
    ],
    events: [
      HistoryEvent('1945', [
        '7 ноября театр открывает первый сезон спектаклями «Красная шапочка» и «Осада Лейдена».',
        '7 қарашада театр алғашқы маусымын «Красная шапочка» және «Осада Лейдена» қойылымдарымен ашады.',
        'On 7 November the theatre opens its first season with "Little Red Riding Hood" and "The Siege of Leiden".',
      ]),
      HistoryEvent('1948', [
        '1 мая рождается казахская труппа, которая позже стала самостоятельным театром.',
        '1 мамырда қазақ труппасы дүниеге келеді, кейін ол дербес театрға айналды.',
        'On 1 May the Kazakh company is born; it later becomes a separate theatre.',
      ]),
      HistoryEvent('1981', [
        'Строится нынешнее здание театра.',
        'Театрдың қазіргі ғимараты салынады.',
        'The present theatre building is constructed.',
      ]),
      HistoryEvent('2025', [
        'В марте начинается капитальная реконструкция здания.',
        'Наурызда ғимаратты күрделі қайта жаңарту басталады.',
        'In March a major reconstruction of the building begins.',
      ]),
    ],
  ),

  // ───────────────────────── Дворец школьников ─────────────────────────
  Landmark(
    id: 'schoolchildren_palace',
    names: ['Дворец школьников', 'Мектеп оқушылары сарайы', 'Palace of Schoolchildren'],
    descriptions: [
      'Построен в 1979–1983 годах (архитекторы В. Ким, А. Зуев, Т. Абильдаев). Здание состоит из павильонов-спиралей с куполом в центре.',
      '1979–1983 жылдары салынған (сәулетшілер В. Ким, А. Зуев, Т. Әбілдаев). Ғимарат ортасында күмбезі бар спираль тәрізді павильондардан тұрады.',
      'Built in 1979–1983 (architects V. Kim, A. Zuev, T. Abildaev). The complex is made of spiral pavilions around a central dome.',
    ],
    year: '1983',
    avatar: 'assets/avatar/schoolchildren_palace.png',
    model: 'assets/3D_models/schoolchildren_palace.glb',
    lat: 43.2375,
    lng: 76.9589,
    facts: [
      [
        'Здание состоит из 12 павильонов, которые образуют спирали, сходящиеся к центральному куполу.',
        'Ғимарат ортадағы күмбезге қарай жинақталатын спираль құрайтын 12 павильоннан тұрады.',
        'The palace consists of 12 pavilions forming spirals that converge on the central dome.',
      ],
      [
        'Купол над праздничным залом имеет диаметр 21 метр и высоту 19 метров.',
        'Мерекелік залдың күмбезінің диаметрі 21 метр, биіктігі 19 метр.',
        'The dome over the festive hall is 21 metres wide and 19 metres high.',
      ],
      [
        'В зале висит люстра на 288 ламп: её вес 3,5 тонны, диаметр 7 метров.',
        'Залда 288 шамы бар люстра ілулі: салмағы 3,5 тонна, диаметрі 7 метр.',
        'A chandelier with 288 lamps hangs in the hall: it weighs 3.5 tonnes and is 7 metres across.',
      ],
      [
        'Рядом с куполом стоит 40-метровая башня обсерватории.',
        'Күмбездің жанында биіктігі 40 метрлік обсерватория мұнарасы тұр.',
        'A 40-metre observatory tower stands next to the dome.',
      ],
      [
        'При строительстве использовали только местные материалы.',
        'Құрылыста тек жергілікті материалдар қолданылған.',
        'Only local materials were used in construction.',
      ],
    ],
    events: [
      HistoryEvent('1936', [
        'В Алма-Ате организуют первый Дом пионеров.',
        'Алма-Атада алғашқы Пионерлер үйі ашылады.',
        'The first House of Pioneers is organised in Alma-Ata.',
      ]),
      HistoryEvent('1962', [
        'Дом пионеров переезжает в новое здание и становится Дворцом пионеров.',
        'Пионерлер үйі жаңа ғимаратқа көшіп, Пионерлер сарайы болады.',
        'The House of Pioneers moves to a new building and becomes the Palace of Pioneers.',
      ]),
      HistoryEvent('1978', [
        'Принято решение построить новый Дворец пионеров и школьников.',
        'Жаңа Пионерлер мен оқушылар сарайын салу туралы шешім қабылданады.',
        'A decision is taken to build a new Palace of Pioneers and Schoolchildren.',
      ]),
      HistoryEvent('1983', [
        '30 сентября открывается новый Дворец.',
        '30 қыркүйекте жаңа сарай ашылады.',
        'On 30 September the new palace opens.',
      ]),
      HistoryEvent('1984', [
        'Здание вносят в реестр памятников республиканского значения.',
        'Ғимарат республикалық маңызы бар ескерткіштер тізіліміне енгізіледі.',
        'The building is entered in the register of monuments of republican significance.',
      ]),
    ],
  ),
];