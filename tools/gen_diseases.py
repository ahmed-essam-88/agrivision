# Generates assets/data/diseases.json. General plant-pathology descriptions written for
# AgriVision from standard extension-level knowledge. Not a substitute for local diagnosis.
# No pesticide products or doses are given on purpose.
import json
D={}
def d(k,en,ar,sym,symar,fac,facar,steps,stepsar,prev,prevar,urgent=False):
    D[k]=dict(en=en,ar=ar,symptoms=dict(en=sym,ar=symar),factors=dict(en=fac,ar=facar),steps=dict(en=steps,ar=stepsar),prevention=dict(en=prev,ar=prevar),urgent=urgent)
GEN_STEP=("Confirm with a local agricultural extension officer or plant clinic before treating. Ask which products are officially approved in your country and follow the label.",
 "أكد التشخيص مع مهندس الإرشاد الزراعي أو عيادة النبات قبل العلاج. اسأل عن المبيدات المسجلة رسميا في بلدك واتبع النشرة.")
d('healthy','Looks healthy','تبدو سليمة',
 'No clear disease symptoms were recognized in this image. The leaf looks like one of the healthy examples the model was trained on.','لم يتم التعرف على أعراض مرضية واضحة في الصورة. الورقة تشبه أمثلة سليمة تدرب عليها النموذج.',
 'A healthy-looking leaf can still carry early infection or non-visible problems such as nutrient or root issues.','الورقة السليمة ظاهريا قد تحمل إصابة مبكرة أو مشاكل غير مرئية مثل نقص العناصر أو مشاكل الجذور.',
 'Keep monitoring. Re-check in a few days and save a new photo if anything changes.','استمر في المتابعة. افحص مرة أخرى بعد أيام وصور من جديد إذا تغير شيء.',
 'Good irrigation, spacing, sanitation and regular scouting.','ري جيد ومسافات مناسبة ونظافة المزرعة وفحص دوري.')
d('apple_scab','Apple scab','جرب التفاح','Olive-green to brown velvety spots on leaves that darken and may curl; rough scabby spots on fruit.','بقع زيتونية إلى بنية مخملية على الأوراق تغمق وقد تلتف؛ بقع خشنة جربية على الثمار.',
 'Cool, wet spring weather; spores overwinter on fallen leaves.','طقس ربيعي بارد ورطب؛ الجراثيم تقضي الشتاء على الأوراق المتساقطة.',
 'Remove and destroy fallen infected leaves; prune for airflow. '+GEN_STEP[0],'أزل الأوراق المتساقطة المصابة وتخلص منها؛ قلم لتحسين التهوية. '+GEN_STEP[1],
 'Resistant varieties, orchard sanitation, open canopy.','أصناف مقاومة، نظافة البستان، تهوية الأشجار.')
d('apple_black_rot','Black rot / frogeye leaf spot','العفن الأسود / تبقع عين الضفدع','Brown spots with purple margins on leaves, rotting fruit that turns black and shrivels, cankers on limbs.','بقع بنية بحواف أرجوانية على الأوراق، وعفن ثمار يسود ويتجعد، وتقرحات على الأفرع.',
 'Warm wet weather, wounds, dead wood and mummified fruit left in the tree.','طقس دافئ ورطب، جروح، وخشب ميت وثمار متحجرة متروكة.',
 'Prune out dead wood and cankers in dry weather; remove mummified fruit. '+GEN_STEP[0],'قلم الخشب الميت والتقرحات في الجو الجاف؛ أزل الثمار المتحجرة. '+GEN_STEP[1],
 'Sanitation, avoiding wounds, good airflow.','النظافة وتجنب الجروح وتهوية جيدة.')
d('cedar_rust','Cedar apple rust','صدأ التفاح (الأرز)','Bright yellow-orange spots on upper leaf surface, later small tube-like structures underneath.','بقع صفراء برتقالية زاهية على السطح العلوي للورقة، ثم تراكيب صغيرة أنبوبية في الأسفل.',
 'Needs a nearby juniper or cedar as the second host; spreads in wet spring weather.','يحتاج عائلا ثانيا قريبا من العرعر أو الأرز؛ ينتشر في الربيع الرطب.',
 'Remove nearby junipers where practical. '+GEN_STEP[0],'أزل أشجار العرعر القريبة إن أمكن. '+GEN_STEP[1],'Resistant varieties and removing the alternate host.','أصناف مقاومة وإزالة العائل البديل.')
d('powdery_mildew','Powdery mildew','البياض الدقيقي','White to gray powdery coating on leaves, shoots or fruit; leaves may curl or yellow.','طبقة بيضاء إلى رمادية مسحوقية على الأوراق أو الفروع أو الثمار؛ قد تلتف الأوراق أو تصفر.',
 'Warm days with humid nights, dense canopy, shade, and excess nitrogen.','نهار دافئ وليالي رطبة، ظل، كثافة الأوراق، وزيادة النيتروجين.',
 'Remove badly infected parts, improve airflow and avoid overhead watering late in the day. '+GEN_STEP[0],'أزل الأجزاء الشديدة الإصابة، حسن التهوية وتجنب الري بالرش في آخر اليوم. '+GEN_STEP[1],
 'Spacing, pruning, resistant varieties, balanced fertilizer.','مسافات مناسبة، تقليم، أصناف مقاومة، تسميد متوازن.')
d('gray_leaf_spot','Gray leaf spot (Cercospora)','تبقع الأوراق الرمادي (سركوسبورا)','Long rectangular tan to gray lesions limited by leaf veins, mostly on lower leaves first.','بقع مستطيلة طويلة بنية إلى رمادية محددة بالعروق، تبدأ غالبا في الأوراق السفلية.',
 'Warm, humid weather, corn residue left on the field, continuous maize.','طقس دافئ رطب، بقايا ذرة في الحقل، زراعة الذرة المتتالية.',
 'Rotate crops and bury or remove residue. '+GEN_STEP[0],'ادخل دورة زراعية وادفن أو أزل البقايا. '+GEN_STEP[1],'Resistant hybrids, rotation, residue management.','هجن مقاومة، دورة زراعية، إدارة البقايا.')
d('common_rust','Common rust','الصدأ الشائع','Small round to oval reddish-brown powdery pustules on both leaf surfaces.','بثرات صغيرة مستديرة إلى بيضاوية بنية محمرة مسحوقية على سطحي الورقة.',
 'Cool, humid weather; spores travel by wind.','طقس بارد رطب؛ تنتقل الجراثيم بالرياح.','Monitor spread; severe early infection needs advice. '+GEN_STEP[0],'تابع الانتشار؛ الإصابة الشديدة المبكرة تحتاج استشارة. '+GEN_STEP[1],'Resistant hybrids, timely planting.','هجن مقاومة وميعاد زراعة مناسب.')
d('nlb','Northern leaf blight','لفحة الأوراق الشمالية','Long cigar-shaped gray-green to tan lesions, 3-15 cm, that can merge and blight the leaf.','بقع طويلة على شكل سيجار رمادية خضراء إلى بنية، 3-15 سم، قد تندمج وتلفح الورقة.',
 'Moderate temperatures with long wet periods or heavy dew; residue.','حرارة معتدلة مع فترات بلل طويلة أو ندى كثيف؛ بقايا المحصول.',
 'Rotate, manage residue, scout before tasseling. '+GEN_STEP[0],'دورة زراعية وإدارة البقايا وفحص قبل ظهور النورة. '+GEN_STEP[1],'Resistant hybrids and rotation.','هجن مقاومة ودورة زراعية.')
d('grape_black_rot','Grape black rot','العفن الأسود في العنب','Brown circular leaf spots with tiny black dots; berries shrivel into hard black mummies.','بقع بنية دائرية على الأوراق بنقاط سوداء دقيقة؛ تتحول الحبات إلى مومياءات سوداء صلبة.',
 'Warm wet weather and infected mummies left in the vineyard.','طقس دافئ رطب وثمار متحجرة مصابة متروكة في الكرم.',
 'Remove mummified berries and infected parts; open the canopy. '+GEN_STEP[0],'أزل الحبات المتحجرة والأجزاء المصابة؛ افتح الشجرة للتهوية. '+GEN_STEP[1],'Sanitation, pruning, airflow.','النظافة والتقليم والتهوية.')
d('esca','Esca (black measles)','الإسكا (الحصبة السوداء)','"Tiger-stripe" yellow or red-brown leaf patterns between veins, small dark spots on berries, internal trunk decay.','نمط "جلد النمر" أصفر أو بني محمر بين العروق، بقع داكنة صغيرة على الحبات، وتعفن داخل الجذع.',
 'A trunk-wood disease complex linked to pruning wounds and vine age.','مجموعة أمراض خشبية مرتبطة بجروح التقليم وعمر الكرمة.',
 'No cure for infected wood. Prune out affected wood in dry weather and protect wounds. '+GEN_STEP[0],'لا علاج للخشب المصاب. قلم الأجزاء المصابة في الجو الجاف واحم الجروح. '+GEN_STEP[1],'Protect pruning wounds; avoid large cuts.','حماية جروح التقليم وتجنب القطع الكبيرة.')
d('grape_leaf_blight','Grape leaf blight (Isariopsis)','لفحة أوراق العنب','Irregular dark brown spots on leaves, usually late in the season, causing early leaf drop.','بقع بنية داكنة غير منتظمة على الأوراق عادة في آخر الموسم وتسبب تساقطا مبكرا.',
 'Warm humid weather and dense canopy.','طقس دافئ رطب وكثافة أوراق.','Improve airflow; remove fallen leaves. '+GEN_STEP[0],'حسن التهوية وأزل الأوراق المتساقطة. '+GEN_STEP[1],'Canopy management and sanitation.','إدارة الشجرة والنظافة.')
d('hlb','Citrus greening (Huanglongbing)','اخضرار الموالح (HLB)','Blotchy asymmetrical yellow mottling of leaves, small lopsided bitter fruit, twig dieback.','اصفرار بقعي غير متماثل على الأوراق، ثمار صغيرة مائلة مرة، وجفاف الأفرع.',
 'Bacterial disease spread by the Asian citrus psyllid and infected plant material.','مرض بكتيري ينتقل بحشرة بسيلا الموالح الآسيوية وبمواد نباتية مصابة.',
 'No cure. Do not move plant material. Report suspected trees to the agriculture authority or extension service at once; they will advise on removal.','لا علاج. لا تنقل مواد نباتية. أبلغ جهة الزراعة أو الإرشاد فورا عن الأشجار المشتبه فيها لتوجيهك.',
 'Certified disease-free nursery trees, psyllid monitoring.','شتلات معتمدة خالية من الأمراض ومراقبة الحشرة الناقلة.',True)
d('bacterial_spot','Bacterial spot','التبقع البكتيري','Small water-soaked spots that turn dark, often with a yellow halo; raised scabby spots on fruit; leaf drop.','بقع صغيرة مائية تتحول داكنة غالبا بهالة صفراء؛ بقع جربية بارزة على الثمار؛ تساقط الأوراق.',
 'Warm, wet weather and splashing water; infected seed or transplants.','طقس دافئ ورطب وتناثر الماء؛ بذور أو شتلات مصابة.',
 'Avoid working in wet plants and overhead watering; remove badly affected plants. '+GEN_STEP[0],'تجنب العمل بين النباتات المبتلة والري بالرش؛ أزل النباتات الشديدة الإصابة. '+GEN_STEP[1],
 'Clean certified seed, rotation, drip irrigation.','بذور نظيفة معتمدة، دورة زراعية، ري بالتنقيط.')
d('early_blight','Early blight','اللفحة المبكرة','Brown spots with concentric rings ("target" look) on older leaves, yellowing around spots, may reach stems and fruit.','بقع بنية بحلقات متداخلة (شكل الهدف) على الأوراق الأكبر سنا مع اصفرار حولها، وقد تصل للسيقان والثمار.',
 'Warm humid weather, plant stress, low nitrogen, infected residue.','طقس دافئ رطب، إجهاد النبات، نقص النيتروجين، بقايا مصابة.',
 'Remove lowest affected leaves, mulch, keep foliage dry. '+GEN_STEP[0],'أزل الأوراق السفلى المصابة، استخدم مهاد، وابق الأوراق جافة. '+GEN_STEP[1],'Rotation, mulch, drip irrigation, balanced nutrition.','دورة زراعية، مهاد، ري بالتنقيط، تغذية متوازنة.')
d('late_blight','Late blight','اللفحة المتأخرة','Water-soaked greasy gray-green blotches that turn brown-black; white fuzzy growth under leaves in humid mornings; fast spread.','بقع مائية دهنية رمادية خضراء تتحول بنية سوداء؛ نمو أبيض زغبي أسفل الورقة في الصباح الرطب؛ انتشار سريع.',
 'Cool, wet, humid weather; spreads very fast by wind and rain.','طقس بارد ورطب؛ ينتشر بسرعة بالرياح والمطر.',
 'Act quickly: remove and bag infected plants, do not compost them, and contact extension services urgently because it can destroy a field in days. '+GEN_STEP[0],'تصرف بسرعة: أزل النباتات المصابة وضعها في أكياس ولا تحولها لسماد، وتواصل مع الإرشاد فورا فقد يدمر الحقل في أيام. '+GEN_STEP[1],
 'Certified seed tubers, resistant varieties, avoid overhead watering, good airflow.','تقاو معتمدة، أصناف مقاومة، تجنب الري بالرش، تهوية جيدة.',True)
d('leaf_mold','Leaf mold','عفن الأوراق (البلا)','Pale green to yellow spots on the upper leaf surface with olive-gray velvety mold underneath.','بقع خضراء شاحبة إلى صفراء على السطح العلوي مع عفن زيتوني رمادي مخملي أسفل الورقة.',
 'High humidity (above ~85%), poor ventilation, common in greenhouses.','رطوبة عالية، تهوية ضعيفة، شائع في البيوت المحمية.',
 'Ventilate, lower humidity, remove affected leaves. '+GEN_STEP[0],'هوّ جيدا، خفض الرطوبة، أزل الأوراق المصابة. '+GEN_STEP[1],'Ventilation, spacing, resistant varieties.','تهوية، مسافات، أصناف مقاومة.')
d('septoria','Septoria leaf spot','تبقع السبتوريا','Many small round spots with dark borders and gray centers (tiny black dots inside), starting on lower leaves.','بقع صغيرة كثيرة مستديرة بحواف داكنة ومراكز رمادية (نقاط سوداء دقيقة) تبدأ بالأوراق السفلية.',
 'Warm, wet weather; splashing water; infected residue.','طقس دافئ رطب؛ تناثر الماء؛ بقايا مصابة.','Remove lower infected leaves; mulch; keep leaves dry. '+GEN_STEP[0],'أزل الأوراق السفلية المصابة، استخدم مهادا وأبق الأوراق جافة. '+GEN_STEP[1],'Rotation, sanitation, drip irrigation.','دورة زراعية ونظافة وري بالتنقيط.')
d('spider_mites','Spider mites damage','أضرار العنكبوت الأحمر','Fine pale stippling, bronzing or yellowing of leaves, fine webbing on the underside; tiny moving dots.','نقط شاحبة دقيقة، تبرنز أو اصفرار الأوراق، خيوط حريرية دقيقة أسفل الورقة؛ نقاط صغيرة متحركة.',
 'Hot dry dusty conditions, water-stressed plants, killing of natural enemies.','حرارة وجفاف وغبار، نباتات مجهدة مائيا، قتل الأعداء الطبيعيين.',
 'Check the underside with a hand lens; rinse leaves; reduce dust and water stress. '+GEN_STEP[0],'افحص أسفل الورقة بعدسة؛ اغسل الأوراق؛ قلل الغبار والإجهاد المائي. '+GEN_STEP[1],'Regular scouting, avoiding dust and drought stress.','فحص دوري وتجنب الغبار والعطش.')
d('target_spot','Target spot','التبقع الهدفي','Brown spots with concentric rings on leaves and fruit; resembles early blight.','بقع بنية بحلقات متداخلة على الأوراق والثمار؛ تشبه اللفحة المبكرة.',
 'Warm humid weather, dense canopy.','طقس دافئ رطب، كثافة الأوراق.','Improve airflow; remove affected leaves. '+GEN_STEP[0],'حسن التهوية وأزل الأوراق المصابة. '+GEN_STEP[1],'Rotation, spacing, sanitation.','دورة زراعية ومسافات ونظافة.')
d('tylcv','Tomato yellow leaf curl virus','فيروس تجعد واصفرار أوراق الطماطم','Upward curling and yellowing of young leaves, stunting, flower drop and poor fruit set.','تجعد الأوراق الحديثة لأعلى واصفرارها، وتقزم، وتساقط الأزهار وضعف العقد.',
 'Virus spread by whiteflies; no cure for infected plants.','فيروس تنقله الذبابة البيضاء؛ لا علاج للنباتات المصابة.',
 'Remove infected plants early, control whiteflies (nets, sticky traps). '+GEN_STEP[0],'أزل النباتات المصابة مبكرا، وكافح الذبابة البيضاء (شبك، مصائد لاصقة). '+GEN_STEP[1],'Resistant varieties, insect-proof nets, healthy transplants.','أصناف مقاومة وشبك واقٍ وشتلات سليمة.')
d('tmv','Tomato mosaic virus','فيروس موزايك الطماطم','Light and dark green mottling, distorted narrow leaves, stunted growth.','تبرقش بالأخضر الفاتح والداكن، أوراق مشوهة ضيقة، وتقزم.',
 'Spread by contact, tools, hands and infected seed.','ينتقل بالملامسة والأدوات والأيدي والبذور المصابة.','Remove infected plants, wash hands and disinfect tools. '+GEN_STEP[0],'أزل النباتات المصابة، اغسل يديك وعقم الأدوات. '+GEN_STEP[1],'Clean seed, sanitation, resistant varieties.','بذور نظيفة ونظافة وأصناف مقاومة.')
d('leaf_scorch','Leaf scorch','لفحة الأوراق','Small purple spots that enlarge with dark borders; leaves look scorched and dry.','بقع أرجوانية صغيرة تتسع بحواف داكنة؛ تبدو الأوراق محروقة وجافة.',
 'Warm, wet weather; infected old leaves.','طقس دافئ ورطب؛ أوراق قديمة مصابة.','Remove infected old leaves; avoid overhead watering. '+GEN_STEP[0],'أزل الأوراق القديمة المصابة وتجنب الري بالرش. '+GEN_STEP[1],'Resistant varieties, spacing, sanitation.','أصناف مقاومة ومسافات ونظافة.')
json.dump(D,open('assets/data/diseases.json','w'),ensure_ascii=False)
print(len(D))
