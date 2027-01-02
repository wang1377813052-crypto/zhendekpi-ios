import SwiftUI

/// 「新帝上岗指南」规则卡：开始页的玩法说明与开局教学共用。
struct RulesCardView: View {
    var buttonTitle: String = "朕知道了，上朝！"
    var onClose: () -> Void

    private let rules: [(tag: String, text: String)] = [
        ("行", "拖动左下角摇杆巡视皇城，人物可自由走动；走近任何一位大人，他会拦驾启奏。"),
        ("折", "每批阅一件奏折耗费一日，满 \(GameState.termDays) 日自动进行月度 KPI 考核。"),
        ("考", "国库、民心、威望、龙体、兵力五项指标，综合平均分决定本月评级（S ~ D）。"),
        ("危", "除兵力外，任何一项归零，龙椅就坐不稳了——直接触发退位结局。"),
        ("奏", "头顶带「奏」字的大人还有事要奏；字消失了，说明他今天词穷，去别处转转吧。"),
        ("游", "出南门去郊野、驿站一带巡游，脚下走得多远，越容易撞见奇遇。"),
        ("兵", "征战面板可看天下舆图、出兵征讨四方，招兵买马；后宫与太医院则关系子嗣与龙体。")
    ]

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 10) {
                        SealTag(text: "谕", size: 34)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("新帝上岗指南")
                                .font(Fonts.title(27))
                                .foregroundColor(Palette.ink)
                            Text("奉天承运 · 批红之前先看这个")
                                .font(Fonts.brush(18))
                                .foregroundColor(Palette.crimson)
                        }
                    }

                    bundleImage("ui_divider_cloud")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 20)
                        .frame(maxWidth: .infinity)

                    ForEach(rules.indices, id: \.self) { idx in
                        let rule = rules[idx]
                        HStack(alignment: .top, spacing: 10) {
                            SealTag(text: rule.tag, size: 26)
                            Text(rule.text)
                                .font(Fonts.body(15.5))
                                .foregroundColor(Palette.ink)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    Button(buttonTitle, action: onClose)
                        .buttonStyle(CrimsonButtonStyle())
                        .padding(.top, 4)
                }
                .paperCard(padding: 26)
                .frame(width: min(proxy.size.width - 32, 540))
                .padding(.vertical, 24)
                .frame(width: proxy.size.width, alignment: .center)
                .frame(minHeight: proxy.size.height, alignment: .center)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}
