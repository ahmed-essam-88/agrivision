# Generates assets/data/crops.json. Kc values: rounded typical values from FAO Irrigation and
# Drainage Paper 56 (Allen et al., 1998), Tables 12 and 17. Growth durations and water needs are
# typical ranges, not guarantees; they vary with variety, climate and management.
import json
# id, ar, en, sci, cat, kc(ini,mid,end), stages days(ini,dev,mid,late), water mm/season, climate(en,ar), soil(en,ar), sun(en,ar), diseases[(en,ar)], pests[(en,ar)], harvest(en,ar)
C=[]
def add(*a): C.append(a)
add('tomato','طماطم','Tomato','Solanum lycopersicum','vegetables',(0.6,1.15,0.8),(30,40,40,25),600,
 ('Warm season; best 18-27 C; sensitive to frost and heat above 35 C','موسم دافئ؛ الأفضل 18-27 م؛ حساس للصقيع والحرارة فوق 35 م'),
 ('Well-drained loam, pH 6.0-6.8','تربة طميية جيدة الصرف، حموضة 6.0-6.8'),('Full sun, 6+ hours','شمس كاملة 6 ساعات أو أكثر'),
 [('Early blight','اللفحة المبكرة'),('Late blight','اللفحة المتأخرة'),('Leaf mold','عفن الأوراق'),('Septoria leaf spot','تبقع السبتوريا'),('Yellow leaf curl virus','فيروس تجعد الأوراق الأصفر')],
 [('Whitefly','الذبابة البيضاء'),('Spider mites','العنكبوت الأحمر'),('Tuta absoluta (leaf miner)','حفار أوراق الطماطم')],
 ('Harvest when fruit is fully colored and slightly firm, about 70-90 days after transplanting','القطف عند اكتمال اللون مع بعض الصلابة، حوالي 70-90 يوما بعد الشتل'))
add('potato','بطاطس','Potato','Solanum tuberosum','vegetables',(0.5,1.15,0.75),(25,30,45,30),500,
 ('Cool season; tuber growth best at 15-20 C','موسم بارد؛ نمو الدرنات الأفضل عند 15-20 م'),
 ('Loose, well-drained sandy loam, pH 5.5-6.5','تربة رملية طميية مفككة جيدة الصرف، حموضة 5.5-6.5'),('Full sun','شمس كاملة'),
 [('Late blight','اللفحة المتأخرة'),('Early blight','اللفحة المبكرة'),('Bacterial wilt','الذبول البكتيري'),('Black scurf','التقرح الأسود')],
 [('Potato tuber moth','فراشة درنات البطاطس'),('Aphids','المن'),('Wireworms','الديدان السلكية')],
 ('Harvest 90-120 days after planting when vines die back; cure skins before storage','الحصاد بعد 90-120 يوما عند جفاف العروش؛ يتم تقسية القشرة قبل التخزين'))
add('wheat','قمح','Wheat','Triticum aestivum','grains',(0.3,1.15,0.25),(20,30,50,30),450,
 ('Cool-season cereal; sow in autumn/winter in Egypt (Nov-Dec)','محصول شتوي؛ يزرع في مصر في نوفمبر وديسمبر'),
 ('Clay loam to loam, pH 6.0-7.5','طينية طميية إلى طميية، حموضة 6.0-7.5'),('Full sun','شمس كاملة'),
 [('Rusts (yellow, brown, stem)','الأصداء (الصفراء والبنية والساق)'),('Powdery mildew','البياض الدقيقي'),('Septoria leaf blotch','تبقع السبتوريا')],
 [('Aphids','المن'),('Armyworm','دودة ورق'),('Pink stem borer','ثاقبة الساق الوردية')],
 ('Harvest when grain is hard and plants golden, about 140-170 days from sowing','الحصاد عند صلابة الحبوب واصفرار النبات، حوالي 140-170 يوما من الزراعة'))
add('maize','ذرة شامية','Maize (corn)','Zea mays','grains',(0.3,1.2,0.6),(25,40,40,30),550,
 ('Warm season; 20-30 C; needs frost-free period','موسم دافئ؛ 20-30 م؛ يحتاج فترة بلا صقيع'),
 ('Deep, well-drained loam, pH 5.8-7.0','تربة عميقة جيدة الصرف، حموضة 5.8-7.0'),('Full sun','شمس كاملة'),
 [('Common rust','الصدأ الشائع'),('Northern leaf blight','لفحة الأوراق الشمالية'),('Gray leaf spot','تبقع الأوراق الرمادي')],
 [('Fall armyworm','دودة الحشد الخريفية'),('Corn borer','ثاقبة الذرة'),('Aphids','المن')],
 ('Green ears about 75-90 days; dry grain 120-140 days after sowing','الكيزان الخضراء بعد 75-90 يوما؛ الحبوب الجافة بعد 120-140 يوما'))
add('rice','أرز','Rice','Oryza sativa','grains',(1.05,1.2,0.9),(30,30,60,30),1100,
 ('Warm season; needs standing water; 20-35 C','موسم دافئ؛ يحتاج غمر بالماء؛ 20-35 م'),
 ('Heavy clay or clay loam that holds water','تربة طينية ثقيلة تحتفظ بالماء'),('Full sun','شمس كاملة'),
 [('Blast','اللفحة'),('Brown spot','التبقع البني'),('Sheath blight','لفحة الغمد')],
 [('Rice stem borer','ثاقبة ساق الأرز'),('Rice water weevil','سوسة الأرز المائية')],
 ('Harvest when 80-85% of grains are straw-colored, about 120-150 days','الحصاد عندما تصبح 80-85% من الحبوب بلون القش، حوالي 120-150 يوما'))
add('cotton','قطن','Cotton','Gossypium barbadense','field',(0.35,1.15,0.7),(30,50,60,55),700,
 ('Warm season; 21-32 C; long frost-free season','موسم دافئ؛ 21-32 م؛ موسم طويل بلا صقيع'),
 ('Deep loam or clay loam, pH 6.0-7.5','تربة طميية أو طينية عميقة، حموضة 6.0-7.5'),('Full sun','شمس كاملة'),
 [('Fusarium wilt','ذبول الفيوزاريوم'),('Damping-off','موت البادرات'),('Leaf spots','تبقعات الأوراق')],
 [('Cotton leafworm','دودة ورق القطن'),('Bollworms','ديدان اللوز'),('Whitefly','الذبابة البيضاء'),('Aphids','المن')],
 ('Pick when bolls open fully, about 150-180 days after sowing, in several passes','الجني عند تفتح اللوز، حوالي 150-180 يوما من الزراعة، على عدة جنيات'))
add('onion','بصل','Onion (dry)','Allium cepa','vegetables',(0.7,1.05,0.75),(15,25,70,40),450,
 ('Cool for leaf growth, warm and dry for bulbing','بارد لنمو الأوراق، ودافئ وجاف لتكوين الأبصال'),
 ('Fertile, well-drained loam, pH 6.0-7.0','طميية خصبة جيدة الصرف، حموضة 6.0-7.0'),('Full sun','شمس كاملة'),
 [('Downy mildew','البياض الزغبي'),('Purple blotch','التبقع الأرجواني'),('White rot','العفن الأبيض')],
 [('Onion thrips','تربس البصل'),('Onion fly','ذبابة البصل')],
 ('Harvest when 50-70% of tops fall over; cure in shade before storage','الحصاد عند سقوط 50-70% من العروش؛ تجفف في الظل قبل التخزين'))
add('garlic','ثوم','Garlic','Allium sativum','vegetables',(0.7,1.0,0.7),(20,30,60,40),400,
 ('Cool season; sow in autumn','موسم بارد؛ يزرع في الخريف'),('Loose, well-drained loam','تربة مفككة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('White rot','العفن الأبيض'),('Rust','الصدأ'),('Downy mildew','البياض الزغبي')],[('Thrips','التربس'),('Bulb mites','حلم الأبصال')],
 ('Harvest when lower leaves yellow, about 150-180 days','الحصاد عند اصفرار الأوراق السفلية، حوالي 150-180 يوما'))
add('cucumber','خيار','Cucumber','Cucumis sativus','vegetables',(0.6,1.0,0.75),(20,30,40,15),450,
 ('Warm season; 20-30 C; frost sensitive','موسم دافئ؛ 20-30 م؛ حساس للصقيع'),('Light, fertile, well-drained soil, pH 6.0-7.0','تربة خفيفة خصبة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Powdery mildew','البياض الدقيقي'),('Downy mildew','البياض الزغبي'),('Damping-off','موت البادرات')],[('Whitefly','الذبابة البيضاء'),('Spider mites','العنكبوت الأحمر'),('Aphids','المن')],
 ('Harvest every 1-3 days when fruit is young and firm, from 50-70 days','القطف كل 1-3 أيام والثمار صغيرة وصلبة، بعد 50-70 يوما'))
add('pepper','فلفل','Bell pepper','Capsicum annuum','vegetables',(0.6,1.05,0.9),(25,35,40,20),600,
 ('Warm season; 20-30 C','موسم دافئ؛ 20-30 م'),('Well-drained loam, pH 6.0-6.8','طميية جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Bacterial spot','التبقع البكتيري'),('Phytophthora blight','لفحة الفيتوفثورا'),('Powdery mildew','البياض الدقيقي')],[('Aphids','المن'),('Thrips','التربس'),('Whitefly','الذبابة البيضاء')],
 ('Harvest green or colored fruit 65-90 days after transplanting','القطف أخضر أو ملون بعد 65-90 يوما من الشتل'))
add('eggplant','باذنجان','Eggplant','Solanum melongena','vegetables',(0.6,1.05,0.9),(30,40,40,20),600,
 ('Warm season; 22-30 C','موسم دافئ؛ 22-30 م'),('Fertile well-drained loam','طميية خصبة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Verticillium wilt','ذبول الفرتسيليوم'),('Phomopsis blight','لفحة الفوموبسيس')],[('Spider mites','العنكبوت الأحمر'),('Whitefly','الذبابة البيضاء'),('Aphids','المن')],
 ('Harvest while skin is glossy, about 70-85 days from transplanting','القطف والقشرة لامعة، حوالي 70-85 يوما من الشتل'))
add('squash','كوسة','Squash (zucchini)','Cucurbita pepo','vegetables',(0.5,0.95,0.75),(20,30,25,15),400,
 ('Warm season; 18-30 C','موسم دافئ؛ 18-30 م'),('Fertile well-drained loam','طميية خصبة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Powdery mildew','البياض الدقيقي'),('Viruses (e.g. mosaic)','الفيروسات (مثل الموزايك)')],[('Whitefly','الذبابة البيضاء'),('Aphids','المن')],
 ('Harvest small fruit every 2-3 days, from 45-60 days','القطف والثمار صغيرة كل 2-3 أيام، بعد 45-60 يوما'))
add('watermelon','بطيخ','Watermelon','Citrullus lanatus','fruits',(0.4,1.0,0.75),(20,30,30,30),500,
 ('Hot, sunny season; 22-35 C','موسم حار مشمس؛ 22-35 م'),('Sandy loam, pH 6.0-7.0','رملية طميية'),('Full sun','شمس كاملة'),
 [('Fusarium wilt','ذبول الفيوزاريوم'),('Powdery mildew','البياض الدقيقي')],[('Aphids','المن'),('Melon fly','ذبابة الفاكهة'),('Spider mites','العنكبوت الأحمر')],
 ('Harvest 80-100 days after sowing when the tendril near the fruit dries','الحصاد بعد 80-100 يوما عند جفاف المحلاق قرب الثمرة'))
add('strawberry','فراولة','Strawberry','Fragaria x ananassa','fruits',(0.4,0.85,0.75),(20,30,25,10),500,
 ('Cool season; 15-25 C','موسم بارد؛ 15-25 م'),('Well-drained sandy loam, pH 5.5-6.5','رملية طميية جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Gray mold (Botrytis)','العفن الرمادي'),('Leaf scorch','لفحة الأوراق'),('Powdery mildew','البياض الدقيقي')],[('Spider mites','العنكبوت الأحمر'),('Aphids','المن')],
 ('Harvest when fully red, from about 90-120 days after planting runners','القطف عند احمرار الثمرة، بعد حوالي 90-120 يوما من زراعة الشتلات'))
add('grape','عنب','Grape','Vitis vinifera','fruits',(0.3,0.7,0.45),(20,40,120,60),600,
 ('Warm dry summers; cold winter rest','صيف دافئ جاف وشتاء بارد للراحة'),('Well-drained, moderately fertile soil, pH 5.5-7.0','تربة جيدة الصرف متوسطة الخصوبة'),('Full sun','شمس كاملة'),
 [('Powdery mildew','البياض الدقيقي'),('Downy mildew','البياض الزغبي'),('Black rot','العفن الأسود')],[('Mealybugs','البق الدقيقي'),('Thrips','التربس')],
 ('Harvest when berries reach target sugar and color','الحصاد عند وصول الحبات للحلاوة واللون المطلوبين'))
add('citrus','موالح (برتقال)','Citrus (orange)','Citrus sinensis','fruits',(0.7,0.65,0.7),(60,90,120,95),900,
 ('Subtropical; frost sensitive','شبه استوائي؛ حساس للصقيع'),('Deep, well-drained loam, pH 6.0-7.5','تربة عميقة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Citrus canker','تقرح الموالح'),('Greening (HLB)','اخضرار الموالح'),('Gummosis','الصمغ')],[('Citrus leafminer','صانعة أنفاق الموالح'),('Scale insects','الحشرات القشرية'),('Mediterranean fruit fly','ذبابة فاكهة البحر المتوسط')],
 ('Harvest when fruit reaches color and sugar-acid balance, usually in winter','الحصاد عند اللون والتوازن بين الحلاوة والحموضة، غالبا في الشتاء'))
add('olive','زيتون','Olive','Olea europaea','fruits',(0.65,0.7,0.7),(30,90,120,60),600,
 ('Mediterranean; tolerates drought, sensitive to hard frost','متوسطي؛ يتحمل الجفاف ويتأثر بالصقيع الشديد'),('Well-drained, tolerates poor soils','جيد الصرف ويتحمل الأراضي الفقيرة'),('Full sun','شمس كاملة'),
 [('Peacock spot','عين الطاووس'),('Verticillium wilt','ذبول الفرتسيليوم')],[('Olive fruit fly','ذبابة ثمار الزيتون'),('Olive psyllid','بسيلا الزيتون')],
 ('Harvest in autumn, green for table olives or when ripe for oil','الحصاد في الخريف، أخضر للمائدة أو ناضج للزيت'))
add('date_palm','نخيل البلح','Date palm','Phoenix dactylifera','fruits',(0.9,0.95,0.95),(60,90,120,95),1800,
 ('Hot dry climate; tolerates salinity','مناخ حار جاف؛ يتحمل الملوحة'),('Sandy to loamy, tolerates salty soil','رملية إلى طميية؛ يتحمل الملوحة'),('Full sun','شمس كاملة'),
 [('Bayoud (Fusarium)','البيوض'),('Black scorch','اللفحة السوداء')],[('Red palm weevil','سوسة النخيل الحمراء'),('Dust mites','حلم الغبار')],
 ('Harvest at khalal, rutab or tamr stage depending on variety','الحصاد في طور الخلال أو الرطب أو التمر حسب الصنف'))
add('mango','مانجو','Mango','Mangifera indica','fruits',(0.85,0.85,0.8),(60,90,120,95),1000,
 ('Tropical to subtropical; frost sensitive','استوائي إلى شبه استوائي؛ حساس للصقيع'),('Deep well-drained soil, pH 5.5-7.5','تربة عميقة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Powdery mildew','البياض الدقيقي'),('Anthracnose','الأنثراكنوز'),('Malformation','التشوه الزهري')],[('Fruit flies','ذبابة الفاكهة'),('Mealybugs','البق الدقيقي')],
 ('Harvest when shoulders fill out, 100-150 days after flowering depending on variety','الحصاد عند امتلاء الأكتاف، 100-150 يوما بعد الإزهار حسب الصنف'))
add('apple','تفاح','Apple','Malus domestica','fruits',(0.5,0.95,0.7),(20,70,120,60),700,
 ('Needs winter chilling hours; temperate','يحتاج ساعات برودة شتوية؛ معتدل'),('Well-drained loam, pH 6.0-7.0','طميية جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Apple scab','جرب التفاح'),('Fire blight','اللفحة النارية'),('Powdery mildew','البياض الدقيقي')],[('Codling moth','دودة ثمار التفاح'),('Aphids','المن')],
 ('Harvest when seeds darken and fruit separates easily','الحصاد عند اسمرار البذور وسهولة انفصال الثمرة'))
add('faba_bean','فول بلدي','Faba bean','Vicia faba','legumes',(0.5,1.15,0.3),(15,25,35,15),400,
 ('Cool season; 15-22 C; sow Oct-Nov in Egypt','موسم بارد؛ 15-22 م؛ يزرع أكتوبر ونوفمبر'),('Clay loam, pH 6.5-7.5','طينية طميية'),('Full sun','شمس كاملة'),
 [('Chocolate spot','التبقع الشيكولاتي'),('Rust','الصدأ'),('Broomrape (parasitic weed)','الهالوك')],[('Aphids','المن'),('Leafminers','صانعات الأنفاق')],
 ('Green pods 100-120 days; dry seed 150-180 days','القرون الخضراء 100-120 يوما؛ البذور الجافة 150-180 يوما'))
add('lentil','عدس','Lentil','Lens culinaris','legumes',(0.4,1.1,0.3),(20,30,60,40),300,
 ('Cool dry season','موسم بارد جاف'),('Light to medium, well-drained soil','تربة خفيفة إلى متوسطة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Ascochyta blight','لفحة الأسكوكيتا'),('Rust','الصدأ'),('Wilt','الذبول')],[('Aphids','المن')],
 ('Harvest when lower pods turn brown, about 110-130 days','الحصاد عند اسمرار القرون السفلية، حوالي 110-130 يوما'))
add('peanut','فول سوداني','Peanut','Arachis hypogaea','legumes',(0.4,1.15,0.6),(25,35,45,25),550,
 ('Warm season; 22-30 C','موسم دافئ؛ 22-30 م'),('Light sandy loam, pH 5.8-7.0','رملية طميية خفيفة'),('Full sun','شمس كاملة'),
 [('Leaf spots','تبقعات الأوراق'),('Aspergillus (aflatoxin risk) in storage','الأسبرجلس (خطر الأفلاتوكسين) أثناء التخزين')],[('Aphids','المن'),('Termites','النمل الأبيض')],
 ('Harvest when leaves yellow, 110-140 days; dry pods well','الحصاد عند اصفرار الأوراق بعد 110-140 يوما؛ يجفف جيدا'))
add('sugar_beet','بنجر السكر','Sugar beet','Beta vulgaris','field',(0.35,1.2,0.7),(30,45,90,15),650,
 ('Cool to moderate; sow autumn in Egypt','معتدل إلى بارد؛ يزرع خريفا في مصر'),('Deep loam, tolerates some salinity','طميية عميقة؛ يتحمل بعض الملوحة'),('Full sun','شمس كاملة'),
 [('Cercospora leaf spot','تبقع السركوسبورا'),('Root rot','عفن الجذور'),('Powdery mildew','البياض الدقيقي')],[('Beet armyworm','دودة ورق البنجر'),('Aphids','المن')],
 ('Harvest 180-210 days after sowing','الحصاد بعد 180-210 يوما من الزراعة'))
add('sugarcane','قصب السكر','Sugarcane','Saccharum officinarum','field',(0.4,1.25,0.75),(50,70,220,140),1500,
 ('Warm, high-light climate','مناخ دافئ وإضاءة عالية'),('Deep fertile loam','طميية عميقة خصبة'),('Full sun','شمس كاملة'),
 [('Smut','التفحم'),('Red rot','العفن الأحمر')],[('Sugarcane borers','ثاقبات القصب')],
 ('Harvest 10-14 months after planting','الحصاد بعد 10-14 شهرا من الزراعة'))
add('sunflower','عباد الشمس','Sunflower','Helianthus annuus','field',(0.35,1.0,0.35),(25,35,45,25),500,
 ('Warm season; tolerates heat','موسم دافئ؛ يتحمل الحرارة'),('Deep well-drained soil','تربة عميقة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Downy mildew','البياض الزغبي'),('Head rot','عفن القرص')],[('Birds','الطيور'),('Aphids','المن')],
 ('Harvest when the back of the head turns yellow-brown','الحصاد عند اصفرار واسمرار ظهر القرص'))
add('carrot','جزر','Carrot','Daucus carota','vegetables',(0.7,1.05,0.95),(20,30,50,20),450,
 ('Cool season; 15-20 C','موسم بارد؛ 15-20 م'),('Deep loose sandy loam, free of stones','رملية طميية عميقة مفككة'),('Full sun','شمس كاملة'),
 [('Alternaria leaf blight','لفحة الألترناريا'),('Cavity spot','التبقع التجويفي')],[('Carrot fly','ذبابة الجزر'),('Nematodes','النيماتودا')],
 ('Harvest 70-120 days after sowing','الحصاد بعد 70-120 يوما من الزراعة'))
add('lettuce','خس','Lettuce','Lactuca sativa','vegetables',(0.7,1.0,0.95),(20,30,15,10),300,
 ('Cool season; 12-20 C, bolts in heat','موسم بارد؛ 12-20 م؛ يتزهر في الحر'),('Fertile loam, moist but well-drained','طميية خصبة رطبة جيدة الصرف'),('Full sun to light shade','شمس إلى ظل خفيف'),
 [('Downy mildew','البياض الزغبي'),('Gray mold','العفن الرمادي')],[('Aphids','المن'),('Slugs','القواقع')],
 ('Harvest 45-65 days after sowing','الحصاد بعد 45-65 يوما من الزراعة'))
add('cabbage','كرنب','Cabbage','Brassica oleracea','vegetables',(0.7,1.05,0.95),(40,60,50,15),450,
 ('Cool season; 15-20 C','موسم بارد؛ 15-20 م'),('Fertile loam, pH 6.0-7.0','طميية خصبة'),('Full sun','شمس كاملة'),
 [('Black rot','العفن الأسود'),('Clubroot','تورم الجذور')],[('Cabbage worms','ديدان الكرنب'),('Aphids','المن')],
 ('Harvest when heads are firm, 70-120 days','الحصاد عند تماسك الرؤوس بعد 70-120 يوما'))
add('okra','بامية','Okra','Abelmoschus esculentus','vegetables',(0.5,1.0,0.9),(20,30,30,20),500,
 ('Hot season; 24-35 C','موسم حار؛ 24-35 م'),('Well-drained loam','طميية جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Powdery mildew','البياض الدقيقي'),('Yellow vein mosaic','موزايك العروق الصفراء')],[('Whitefly','الذبابة البيضاء'),('Jassids','الجاسيد')],
 ('Pick pods every 1-2 days while young, from 50-60 days','قطف القرون كل 1-2 يوم وهي صغيرة بعد 50-60 يوما'))
add('molokhia','ملوخية','Jute mallow (molokhia)','Corchorus olitorius','vegetables',(0.6,1.0,0.9),(15,25,30,20),350,
 ('Hot season; 25-35 C','موسم حار؛ 25-35 م'),('Fertile loam, moist','طميية خصبة رطبة'),('Full sun','شمس كاملة'),
 [('Root rot','عفن الجذور'),('Leaf spots','تبقعات الأوراق')],[('Aphids','المن'),('Caterpillars','اليرقات')],
 ('First cut 40-50 days; repeated cuts afterwards','أول جزة بعد 40-50 يوما ثم جزات متتالية'))
add('mint','نعناع','Mint','Mentha spicata','herbs',(0.6,1.15,1.1),(10,20,25,5),500,
 ('Mild; 15-25 C; prefers moist soil','معتدل؛ 15-25 م؛ يفضل تربة رطبة'),('Moist, fertile soil','تربة رطبة خصبة'),('Sun to partial shade','شمس إلى ظل جزئي'),
 [('Rust','الصدأ'),('Powdery mildew','البياض الدقيقي')],[('Aphids','المن'),('Spider mites','العنكبوت الأحمر')],
 ('Cut stems regularly before flowering','قص السيقان بانتظام قبل الإزهار'))
add('basil','ريحان','Basil','Ocimum basilicum','herbs',(0.5,1.1,0.8),(10,15,25,5),350,
 ('Warm; frost sensitive','دافئ؛ حساس للصقيع'),('Light, well-drained fertile soil','تربة خفيفة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Downy mildew','البياض الزغبي'),('Fusarium wilt','ذبول الفيوزاريوم')],[('Aphids','المن'),('Whitefly','الذبابة البيضاء')],
 ('Pinch tops often; harvest before flowering','قص القمم باستمرار؛ الحصاد قبل الإزهار'))
add('rose','ورد','Rose (ornamental)','Rosa spp.','ornamental',(0.5,0.95,0.8),(20,40,60,30),700,
 ('Temperate; good light and air flow','معتدل؛ ضوء جيد وتهوية'),('Rich well-drained loam, pH 6.0-6.5','طميية غنية جيدة الصرف'),('6+ hours of sun','6 ساعات شمس أو أكثر'),
 [('Black spot','التبقع الأسود'),('Powdery mildew','البياض الدقيقي')],[('Aphids','المن'),('Spider mites','العنكبوت الأحمر')],
 ('Cut flowers when buds begin to open','القطف عند بداية تفتح البراعم'))
add('alfalfa','برسيم حجازي','Alfalfa','Medicago sativa','field',(0.4,1.2,1.15),(10,30,25,10),1000,
 ('Warm to temperate; deep-rooted perennial','دافئ إلى معتدل؛ نبات معمر عميق الجذور'),('Deep well-drained loam, pH 6.5-7.5','طميية عميقة جيدة الصرف'),('Full sun','شمس كاملة'),
 [('Crown and root rots','أعفان التاج والجذور'),('Leaf spots','تبقعات الأوراق')],[('Alfalfa weevil','سوسة البرسيم'),('Aphids','المن')],
 ('Cut at 10% bloom, every 28-35 days','الحش عند 10% إزهار كل 28-35 يوما'))
add('egyptian_clover','برسيم مصري','Egyptian clover (berseem)','Trifolium alexandrinum','field',(0.4,1.15,0.8),(20,30,60,20),700,
 ('Cool season; sown in autumn in Egypt','موسم بارد؛ يزرع خريفا في مصر'),('Clay or loam, tolerates moderate salinity','طينية أو طميية'),('Full sun','شمس كاملة'),
 [('Root rot','عفن الجذور'),('Leaf spots','تبقعات الأوراق')],[('Cutworms','الدودة القارضة'),('Aphids','المن')],
 ('Several cuttings, first after about 60-70 days','عدة حشات، الأولى بعد حوالي 60-70 يوما'))
out=[]
for c in C:
    (i,ar,en,sci,cat,kc,st,w,cl,so,su,di,pe,ha)=c
    out.append(dict(id=i,ar=ar,en=en,sci=sci,cat=cat,kcIni=kc[0],kcMid=kc[1],kcEnd=kc[2],stages=list(st),
      days=sum(st),waterMm=w,climate=dict(en=cl[0],ar=cl[1]),soil=dict(en=so[0],ar=so[1]),sun=dict(en=su[0],ar=su[1]),
      diseases=[dict(en=a,ar=b) for a,b in di],pests=[dict(en=a,ar=b) for a,b in pe],harvest=dict(en=ha[0],ar=ha[1])))
json.dump(out,open('assets/data/crops.json','w'),ensure_ascii=False,indent=0)
print(len(out))
