import Foundation

private func fx(_ items: (KPIStat, Int)...) -> [StatEffect] {
    items.map { StatEffect(stat: $0.0, delta: $0.1) }
}

enum EventLibrary {

    // MARK: - 六位大人

    static let npcs: [NPCDefinition] = [
        NPCDefinition(
            id: "taifu",
            name: "王太傅",
            title: "三朝元老 · 太傅",
            role: "朝政",
            locationName: "金銮殿前",
            intro: "掌管朝政与祖制，话有点密。",
            faceName: "face_taifu"
        ),
        NPCDefinition(
            id: "hubu",
            name: "钱侍郎",
            title: "户部尚书",
            role: "财政",
            locationName: "钱庄门口",
            intro: "管着朕的钱袋子，眉头总皱着。",
            faceName: "face_hubu"
        ),
        NPCDefinition(
            id: "nong",
            name: "赵老农",
            title: "城南百姓代表",
            role: "民生",
            locationName: "集市街",
            intro: "民意的晴雨表，嗓门很大。",
            faceName: "face_nong"
        ),
        NPCDefinition(
            id: "guoshi",
            name: "玄机子",
            title: "钦天监 · 国师",
            role: "玄学",
            locationName: "观星台",
            intro: "上知天文下知地理，就是不太靠谱。",
            faceName: "face_guoshi"
        ),
        NPCDefinition(
            id: "gongzhu",
            name: "长公主",
            title: "陛下御妹",
            role: "宫廷",
            locationName: "御花园",
            intro: "消息灵通，花钱也灵通。",
            faceName: "face_gongzhu"
        ),
        NPCDefinition(
            id: "wujiang",
            name: "铁柱",
            title: "禁军统领",
            role: "军务",
            locationName: "南门牌坊",
            intro: "忠心耿耿，就是总缺钱。",
            faceName: "face_wujiang"
        )
    ]

    static func npc(_ id: String) -> NPCDefinition? {
        npcs.first { $0.id == id }
    }

    // MARK: - 奏折事件

    static let eventsByNPC: [String: [CourtEvent]] = [

        // ============================================================ 王太傅 · 朝政
        "taifu": [
            CourtEvent(
                id: "taifu_1",
                npcId: "taifu",
                title: "月度 KPI 考核办法（修订版）",
                body: "王太傅捧着一卷竹简，神情凝重：「陛下，吏部拟了新的考核办法：今后每月按『国库、民心、威望、龙体』四项指标给您打分。老臣以为……自古哪有给天子打绩效的道理？」",
                choices: [
                    EventChoice(
                        text: "「朕的江山，朕的 KPI，朕签。」",
                        effects: fx((.prestige, 6), (.treasury, 4), (.health, -4)),
                        result: "「准奏」两个字写得龙飞凤舞。吏部连夜印了一百份考核表，满朝文武排队领表，比领俸禄还积极。王太傅捧着表直摇头：「荒唐，荒唐啊……哎，这张给我也留一份。」"
                    ),
                    EventChoice(
                        text: "「准奏，再给太傅加个『考核监督员』的头衔。」",
                        effects: fx((.prestige, 2), (.treasury, 3), (.health, -2)),
                        result: "王太傅从此每天举着算盘追在陛下身后：「陛下，今日民心又跌了一个点！陛下，您慢点走，臣这把老骨头跟不上……」"
                    ),
                    EventChoice(
                        text: "「不签。祖制不可改！」",
                        effects: fx((.prestige, -4), (.health, 4), (.treasury, -3)),
                        result: "考核表原封退回。可太后听说后，从慈宁宫送来一张手写的评分卡，还画了个大大的问号。"
                    )
                ]
            ),
            CourtEvent(
                id: "taifu_2",
                npcId: "taifu",
                title: "御史台集体请辞",
                body: "王太傅长叹：「御史们说，如今弹劾官员要先算『投入产出比』，写三万字奏章不如做三页图表。昨日老御史气哭了，说干了一辈子言官，头一回被要求做『PPT』。」",
                choices: [
                    EventChoice(
                        text: "安抚老臣，恢复传统奏章",
                        effects: fx((.prestige, 5), (.treasury, -4), (.people, 3)),
                        result: "御史们含泪收起了刚学的图表模板，改回蝇头小楷。奏章像雪花一样飞回御案——倍感亲切，就是有点费蜡烛。"
                    ),
                    EventChoice(
                        text: "「让老御史学做 PPT，潮流不可逆。」",
                        effects: fx((.treasury, 5), (.prestige, -3), (.people, -2)),
                        result: "老御史连夜绘制了第一份图表：《论某尚书家后花园违建的三维示意图》。满朝震动，效果拔群。"
                    ),
                    EventChoice(
                        text: "「御史台裁撤一半，末位淘汰。」",
                        effects: fx((.treasury, 8), (.people, -5), (.prestige, -4)),
                        result: "御史台一夜之间安静了许多。某些官员热泪盈眶，联名上书称赞陛下英明。"
                    )
                ]
            ),
            CourtEvent(
                id: "taifu_3",
                npcId: "taifu",
                title: "立储之争（KPI 版）",
                body: "王太傅压低声音：「陛下，几位皇子私下开始互相比拼了。大皇子在工部搞『基建竞赛』，二皇子在户部搞『降本增效』，三皇子……三皇子在御膳房研究如何把一道菜做出三十六道工序。老臣斗胆问一句，这储君，按什么标准定？」",
                choices: [
                    EventChoice(
                        text: "「按月度考核排名，谁分高谁上。」",
                        effects: fx((.prestige, 5), (.health, -3), (.people, 2)),
                        result: "三位皇子从此天不亮就来请安，争着汇报工作。大皇子甚至提交了一份《关于儿臣勤政情况的十八页年终总结》，附带数据图表。"
                    ),
                    EventChoice(
                        text: "「立长，祖制不能变。」",
                        effects: fx((.prestige, 4), (.treasury, -3), (.people, -3)),
                        result: "大皇子喜极而泣，当天就搬进了东宫。二皇子连夜提交了辞职信，三皇子则改研究「东宫布局优化」。"
                    ),
                    EventChoice(
                        text: "「谁先让朕退休享福，谁就是储君。」",
                        effects: fx((.health, 8), (.prestige, -6), (.people, -2)),
                        result: "王太傅沉默良久：「……陛下，这话若是传出去，皇子们怕是会积极帮您『提前退休』。」当晚御膳房的菜，咸了三分。"
                    )
                ]
            )
        ],

        // ============================================================ 钱侍郎 · 财政
        "hubu": [
            CourtEvent(
                id: "hubu_1",
                npcId: "hubu",
                title: "内库告急",
                body: "钱侍郎把账本摊了一地：「陛下！内库银两环比下降三成，宫里这个月的蜡烛钱都快付不起了。臣算了一夜，唯有三个法子。」",
                choices: [
                    EventChoice(
                        text: "加征「皇家体面税」",
                        effects: fx((.treasury, 10), (.people, -7)),
                        result: "税吏们精神抖擞地上了街。百姓们看着新税单，头一回发现原来皇家体面这么贵。"
                    ),
                    EventChoice(
                        text: "宫里开销砍三成，从朕的御膳减起",
                        effects: fx((.treasury, 5), (.people, 5), (.health, -4)),
                        result: "御膳房当晚只上了四菜一汤。陛下吃得清淡，百姓听说后纷纷点赞：「这才是带头过紧日子的好皇帝！」"
                    ),
                    EventChoice(
                        text: "发一期「国库宝」，向百姓借钱理财",
                        effects: fx((.treasury, 9), (.prestige, -3), (.people, -3)),
                        result: "钱庄门口排起长队，百姓踊跃认购。钱侍郎抹了把汗：「陛下，这……利息可是要还的。」陛下摆摆手：「那是下个月陛下的 KPI。」"
                    )
                ]
            ),
            CourtEvent(
                id: "hubu_2",
                npcId: "hubu",
                title: "俸禄拖欠风波",
                body: "钱侍郎愁眉苦脸：「百官俸禄已拖欠两个月。昨日早朝，好几位大人饿得拿不动笏板，连打哈欠的力气都没了。再不发钱，怕是有人要当掉官服了。」",
                choices: [
                    EventChoice(
                        text: "先发一半，剩下的打欠条",
                        effects: fx((.treasury, 3), (.prestige, -4), (.people, 1)),
                        result: "官员们拿着盖了玉玺的欠条面面相觑。礼部尚书小声嘀咕：「头一回见朝廷给臣子打白条。」"
                    ),
                    EventChoice(
                        text: "拿内库珍宝抵俸禄",
                        effects: fx((.prestige, 5), (.treasury, -5), (.people, 2)),
                        result: "百官每人领到一件宫中之物，从花瓶到砚台不等。兵部尚书捧着一面铜镜，若有所思。"
                    ),
                    EventChoice(
                        text: "号召百官「共克时艰」，奉献光荣",
                        effects: fx((.treasury, 6), (.prestige, -5), (.people, -2)),
                        result: "钱侍郎带头捐了半年俸禄，然后悄悄递上一张条子：「臣，快交不起房租了。」"
                    )
                ]
            ),
            CourtEvent(
                id: "hubu_3",
                npcId: "hubu",
                title: "盐铁专营被钻了空子",
                body: "钱侍郎拍着账本：「查出来了！有盐商往盐里掺沙子，还理直气壮说这叫『颗粒度更细，用户体验升级』。臣请求严查，可盐商背后站着好几位勋贵……」",
                choices: [
                    EventChoice(
                        text: "严查到底，一个不饶",
                        effects: fx((.treasury, 8), (.people, 4), (.prestige, -3)),
                        result: "盐商与勋贵哭声震天，陛下被宗室的怨念包围了整整三天。但市场上再也买不到掺沙的盐了，百姓拍手称快。"
                    ),
                    EventChoice(
                        text: "罚一笔巨款，下不为例",
                        effects: fx((.treasury, 10), (.people, -3), (.prestige, -1)),
                        result: "盐商痛快地交了罚款，转头就把罚款摊进了盐价里。百姓摸了摸钱袋，沉默地接受了「升级版的盐」。"
                    ),
                    EventChoice(
                        text: "睁一只眼闭一只眼，收点「咨询费」",
                        effects: fx((.treasury, 6), (.people, -6), (.prestige, -4)),
                        result: "钱侍郎默默收起了证据。当晚，京城最大的盐商抬着几口箱子进了宫。至于箱子里装的是什么——据说是「基层调研特产」。"
                    )
                ]
            )
        ],

        // ============================================================ 赵老农 · 民生
        "nong": [
            CourtEvent(
                id: "nong_1",
                npcId: "nong",
                title: "粮价又双叒涨了",
                body: "赵老农搓着手：「陛下，今年雨水太勤，粮价涨得比韭菜还快。街坊们都说，再涨下去，连窝头都要按个卖了。」",
                choices: [
                    EventChoice(
                        text: "开官仓平抑粮价",
                        effects: fx((.people, 7), (.treasury, -6)),
                        result: "官仓一开，粮价应声回落。赵老农捧着新买的米，头一回觉得陛下的背影这么亲切。"
                    ),
                    EventChoice(
                        text: "发「购粮券」，鼓励大家买粮",
                        effects: fx((.people, 4), (.treasury, -4), (.prestige, 2)),
                        result: "米店门口贴满了花花绿绿的券，百姓乐呵呵地排队。就是有细心的人发现：券的面额，刚好比涨价少一文。"
                    ),
                    EventChoice(
                        text: "让市场自己调节，粮价会回落的",
                        effects: fx((.people, -7), (.treasury, 2), (.health, 3)),
                        result: "赵老农在米店门口站了一下午，最后叹了口气回了家。当晚，陛下收到三封匿名上书——字迹各不相同，骂人的话倒是一模一样。"
                    )
                ]
            ),
            CourtEvent(
                id: "nong_2",
                npcId: "nong",
                title: "城南要修一座桥",
                body: "赵老农搓着手：「陛下，城南的河上只有一座独木桥，赶集的人天天排队，老张头的驴都排哭了。大家盼着修座新桥，哪怕……预算少点也行？」",
                choices: [
                    EventChoice(
                        text: "批预算，修一座气派的石桥",
                        effects: fx((.people, 6), (.treasury, -8), (.prestige, 3)),
                        result: "石桥落成那天，赵老农被请去剪彩。他摸着桥栏感叹：「我这辈子，头一回摸到这么滑溜的石头。」"
                    ),
                    EventChoice(
                        text: "让百姓集资，官府出个名号",
                        effects: fx((.treasury, 2), (.people, -5), (.prestige, -3)),
                        result: "桥修起来了，桥头还立了块功德碑。就是碑文念起来像一份众筹名单，路过的读书人都替朝廷脸红。"
                    ),
                    EventChoice(
                        text: "把旧桥修一修，加固桥墩",
                        effects: fx((.people, 3), (.treasury, -3), (.health, 1)),
                        result: "木匠加固了桥墩，桥上多了块写着「小心慢行」的木牌。老张头的驴终于不用排队了，据说那天它叫得特别欢。"
                    )
                ]
            ),
            CourtEvent(
                id: "nong_3",
                npcId: "nong",
                title: "百姓也想要 KPI",
                body: "赵老农挠着头：「陛下，听说当官的都开始考核了。街坊们就想问问……咱老百姓能不能也评个『幸福指数』？隔壁老王说，他今年的幸福指数目标是八十。」",
                choices: [
                    EventChoice(
                        text: "准！就叫「万民幸福度」，每月张榜",
                        effects: fx((.people, 7), (.prestige, 3), (.health, -3)),
                        result: "榜张贴那天，全城百姓挤在榜下找自己的名字。老王对分数很不服气：「我媳妇包饺子那么香，凭啥只有七十？」"
                    ),
                    EventChoice(
                        text: "搞什么幸福指数，先干活！",
                        effects: fx((.people, -6), (.treasury, 4), (.prestige, -2)),
                        result: "赵老农讷讷地退下了。当晚城南的小酒馆里，多了一个新段子：《陛下心中的统计口径》。"
                    ),
                    EventChoice(
                        text: "用「米价、笑声、炊烟」三项考核地方官",
                        effects: fx((.people, 5), (.prestige, 4), (.treasury, -4)),
                        result: "各地县令连夜学起了「听炊烟、访笑声」。有位县令为了凑高分，跑到田埂上给农夫讲笑话——结果被灌了三碗米酒抬了回去。"
                    )
                ]
            )
        ],

        // ============================================================ 玄机子 · 玄学
        "guoshi": [
            CourtEvent(
                id: "guoshi_1",
                npcId: "guoshi",
                title: "夜观天象，帝星微弱",
                body: "玄机子拂尘一甩：「陛下，臣夜观天象，紫微星忽明忽暗，恐有损圣体。依臣愚见，需服一剂『九转还阳丹』，以固龙体。」",
                choices: [
                    EventChoice(
                        text: "「国师炼的丹，朕信！拿来吧。」",
                        effects: fx((.health, -5), (.treasury, -4), (.prestige, 3)),
                        result: "陛下服丹后精神大振，连着打了六个喷嚏。太医令在门外急得直转圈：「陛下，那丹药的方子里……有朱砂啊！」"
                    ),
                    EventChoice(
                        text: "先让太医令验一验",
                        effects: fx((.health, 4), (.prestige, -2), (.treasury, -1)),
                        result: "太医令验完丹后脸色铁青，默默把药丸锁进了柜子，回头就给陛下开了一副「多喝热水、早睡早起」的方子。"
                    ),
                    EventChoice(
                        text: "「朕的龙体朕清楚，国师先管好星象。」",
                        effects: fx((.health, 2), (.prestige, -4), (.people, 1)),
                        result: "玄机子讪讪地收起丹瓶。当夜紫微星「恰好」大亮，钦天监连夜写了三千字贺表。"
                    )
                ]
            ),
            CourtEvent(
                id: "guoshi_2",
                npcId: "guoshi",
                title: "五百年一遇的祥瑞",
                body: "玄机子两眼放光：「陛下！城南菜地里挖出一块『巨型灵芝』，高八尺，状如祥云！臣以为此乃天降祥瑞，定要办一场大典，昭告天下！」",
                choices: [
                    EventChoice(
                        text: "「大办！越隆重越好。」",
                        effects: fx((.prestige, 7), (.treasury, -7), (.people, 1)),
                        result: "大典办得锣鼓喧天，万民围观。后来厨子悄悄来报：那株灵芝经检验，是一种长得比较有梦想的蘑菇。"
                    ),
                    EventChoice(
                        text: "「先查查是不是种出来的。」",
                        effects: fx((.prestige, 2), (.treasury, 3), (.health, 1)),
                        result: "一查果然是隔壁农家种的食用菌，只是长势喜人。陛下没生气，还顺手把推广新菌种的任务批给了农桑司。"
                    ),
                    EventChoice(
                        text: "借祥瑞之名，减免今年部分赋税",
                        effects: fx((.people, 7), (.prestige, 4), (.treasury, -8)),
                        result: "百姓欢呼震天。玄机子小声嘀咕：「祥瑞还能直接折现的吗？」陛下头也不抬：「这叫取之于民，用之于民心。」"
                    )
                ]
            ),
            CourtEvent(
                id: "guoshi_3",
                npcId: "guoshi",
                title: "天降暴雨，祭天大典要黄",
                body: "玄机子掐指一算：「陛下，明日祭天大典，天道显示……降雨概率百分之七十。这可如何是好？」",
                choices: [
                    EventChoice(
                        text: "「照常举行，朕要与天同淋。」",
                        effects: fx((.prestige, 6), (.health, -6), (.people, 4)),
                        result: "陛下在大雨中纹丝不动地完成了祭典。百姓无不动容，唯有太医令在伞下攥着姜汤，手抖得厉害。"
                    ),
                    EventChoice(
                        text: "「改期，天意不可违。」",
                        effects: fx((.health, 3), (.prestige, -3), (.treasury, -1)),
                        result: "大典改期，百官松了口气。玄机子却沮丧地发现：明天的降雨概率是百分之三十。"
                    ),
                    EventChoice(
                        text: "改到室内举行，省下的预算赏给工匠",
                        effects: fx((.treasury, 3), (.people, 4), (.prestige, -2)),
                        result: "祭典改在偏殿举行，省下的仪仗钱赏了修屋顶的工匠。读书人写诗讽刺朝廷「敬天不诚」，工匠们倒是把诗裱起来挂在了工棚里。"
                    )
                ]
            )
        ],

        // ============================================================ 长公主 · 宫廷
        "gongzhu": [
            CourtEvent(
                id: "gongzhu_1",
                npcId: "gongzhu",
                title: "秋日赏花宴",
                body: "长公主摇着团扇：「皇兄，御花园的桂花开得正好，本宫想在园中办一场赏花宴，请满京城的诰命夫人们来坐坐。预算嘛……皇兄懂的。」",
                choices: [
                    EventChoice(
                        text: "「办！皇家体面不能丢。」",
                        effects: fx((.prestige, 6), (.treasury, -7), (.people, 1)),
                        result: "赏花宴极尽风雅，夫人们回去后纷纷效仿。只有户部尚书看着账本，手抖得连算盘珠子都拨不利索了。"
                    ),
                    EventChoice(
                        text: "「办，但一切从简，省下的银子修御花园的路。」",
                        effects: fx((.treasury, -2), (.prestige, 2), (.people, 4)),
                        result: "宴席上只有清茶与桂花糕，客人们却意外地聊得开心。散席时，几位夫人还顺手帮园丁修了修花枝。"
                    ),
                    EventChoice(
                        text: "「赏花可以，宴会就免了。」",
                        effects: fx((.prestige, -3), (.health, 3), (.treasury, 4)),
                        result: "长公主气得三天没来请安。第四天，她托人送来一幅画：画上是陛下一个人坐在空荡荡的御花园里吃桂花糕。"
                    )
                ]
            ),
            CourtEvent(
                id: "gongzhu_2",
                npcId: "gongzhu",
                title: "驸马的仕途",
                body: "长公主抿了口茶：「皇兄，我家驸马在翰林院抄了三年书，最近总念叨『职业天花板』。你看能不能……给他挪个位置？当然，是按规矩来。」",
                choices: [
                    EventChoice(
                        text: "「直接提为礼部侍郎。」",
                        effects: fx((.prestige, -5), (.people, -3), (.health, 2)),
                        result: "旨意一下，朝野哗然。第二天，御史台的弹劾奏章堆得比陛下还高。驸马本人更是吓得连夜上书请辞，说自己「才疏学浅，恐负圣恩」。"
                    ),
                    EventChoice(
                        text: "「让他去考科举，凭本事。」",
                        effects: fx((.prestige, 5), (.people, 3), (.treasury, 1)),
                        result: "驸马含泪拿起了八股文集。长公主心疼得直抱怨，可三个月后，驸马还真中了举人，满京城都夸皇家家教好。"
                    ),
                    EventChoice(
                        text: "「派去修皇陵，从基层干起。」",
                        effects: fx((.prestige, 2), (.people, 2), (.health, -2)),
                        result: "驸马兴冲冲地去了工地，还真画出了几张不错的图纸。长公主嘴上心疼，给工地送去的点心却是双份的。"
                    )
                ]
            ),
            CourtEvent(
                id: "gongzhu_3",
                npcId: "gongzhu",
                title: "内务府采买疑云",
                body: "长公主压低了嗓子：「皇兄，内务府报上来的采买单子，一个花瓶竟报五千两！本宫让贴身宫女去市集问了问，差不多的东西，八十两就能拿下。这中间……是不是有点猫腻？」",
                choices: [
                    EventChoice(
                        text: "彻查内务府",
                        effects: fx((.treasury, 7), (.people, 4), (.prestige, -1)),
                        result: "一查吓一跳：小小内务府，三年间「搬空」了半个内库。领头的总管被请去喝茶，据说那茶具还是他上个月刚报账买的。"
                    ),
                    EventChoice(
                        text: "让长公主代管内务府",
                        effects: fx((.treasury, 5), (.prestige, 3), (.health, -2)),
                        result: "长公主接过对牌，第二天就带着宫女们把市价表贴满了内务府。采买总管们叫苦不迭，内库倒是肉眼可见地鼓了起来。"
                    ),
                    EventChoice(
                        text: "让内务府自己整改，报个报告上来",
                        effects: fx((.treasury, 1), (.people, -3), (.prestige, -2)),
                        result: "内务府连夜写了一份《关于采买工作的深刻检讨与整改方案》，洋洋洒洒两万字。末页附件：新花瓶的预算申请，八千两。"
                    )
                ]
            )
        ],

        // ============================================================ 铁柱 · 军务
        "wujiang": [
            CourtEvent(
                id: "wujiang_1",
                npcId: "wujiang",
                title: "南门守卫讨饷",
                body: "铁柱抱拳：「陛下！弟兄们站岗三个月没领到赏钱，昨日换防时，愣是饿得没走动了。末将寻思着，是不是先把这月的饷银结了？」",
                choices: [
                    EventChoice(
                        text: "立即补发，再赏每人一壶酒",
                        effects: fx((.treasury, -6), (.prestige, 4), (.people, 2)),
                        result: "禁军士气大振，站岗的腰杆都挺直了。只是户部尚书听说后，抱着一摞账本在宫门口站了半个时辰，谁来劝都不走。"
                    ),
                    EventChoice(
                        text: "先欠着，用「荣誉勋章」激励",
                        effects: fx((.treasury, 4), (.prestige, -5), (.people, -2)),
                        result: "铁柱挠着头，把勋章端端正正地别在盔甲上，小声嘀咕：「……这玩意儿，饿了能下酒吗？」"
                    ),
                    EventChoice(
                        text: "裁掉老弱卫兵，省出军饷",
                        effects: fx((.treasury, 5), (.people, -4), (.prestige, -2)),
                        result: "几位守了三十年城门的老兵含泪脱下号衣。新来的年轻卫兵精神抖擞，就是认不全城里的路，头一天就放跑了三个没带腰牌的官员。"
                    )
                ]
            ),
            CourtEvent(
                id: "wujiang_2",
                npcId: "wujiang",
                title: "京城治安大比武",
                body: "铁柱搓着手：「陛下，最近城南闹贼，百姓夜不敢出。末将想办一场『治安大比武』，让弟兄们练练手，顺便震慑一番。」",
                choices: [
                    EventChoice(
                        text: "「办！办得热闹点。」",
                        effects: fx((.prestige, 4), (.people, 3), (.treasury, -4)),
                        result: "校场上尘土飞扬，百姓们隔着栅栏叫好。城南的贼听说后，默默收拾包袱搬去了邻县。"
                    ),
                    EventChoice(
                        text: "夜间加巡，重点巡逻城南",
                        effects: fx((.people, 5), (.treasury, -3), (.prestige, 2)),
                        result: "夜里城南的灯笼亮成了一串。没几天，一个贼被堵在巷子里，哭着说：「我藏得这么好，你们怎么找到的？」巡夜兵拿灯照了照他：「就你脑子里那点小九九，全城都知道。」"
                    ),
                    EventChoice(
                        text: "把布告贴满全城，重赏举报",
                        effects: fx((.treasury, -2), (.people, 3), (.prestige, 2)),
                        result: "告示贴出去的第三天，城门口就排起了举报的长队——有一半是来举报自家邻居半夜打呼噜的。"
                    )
                ]
            ),
            CourtEvent(
                id: "wujiang_3",
                npcId: "wujiang",
                title: "北方边关要军饷",
                body: "铁柱神色凝重：「陛下，北边送来的急报——边关将士已半年没见着肉了。守将说，再这样下去，恐怕只能把战马的草料分一分了。」",
                choices: [
                    EventChoice(
                        text: "从内库拨款，边关第一",
                        effects: fx((.treasury, -9), (.prestige, 7), (.people, 3)),
                        result: "军饷星夜送往北疆。守将收到银子后，第一件事就是给战马加了顿精料——据说那天的马嘶声，格外嘹亮。"
                    ),
                    EventChoice(
                        text: "发一道嘉奖令，再送两千件棉衣",
                        effects: fx((.treasury, -3), (.prestige, 3), (.people, 2)),
                        result: "棉衣送到时，边关将士捧着嘉奖令反复端详。守将叹了口气：「聊胜于无，好歹是个暖的。」"
                    ),
                    EventChoice(
                        text: "让边关自筹一部分",
                        effects: fx((.treasury, 4), (.prestige, -4), (.people, -5)),
                        result: "守将回信只有八个字：「臣，尽力。陛下，保重。」陛下看了很久，把信折好，压在了奏折堆的最上面。"
                    )
                ]
            )
        ]
    ]
}
