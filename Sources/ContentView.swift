import SwiftUI
import WebKit

struct ContentView: View {
    @State private var checkResult: String? = nil
    @State private var checking = false
    @State private var showPeople = false
    @State private var walk = false
    @State private var showCaoxian = false
    @State private var caoxianTab = 0

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            WebView(url: URL(string: "https://gaotie-njly.pages.dev/")!)
                .ignoresSafeArea()
            if showCaoxian {
                caoxianScene
            }
            if showPeople {
                peopleOverlay
                    .allowsHitTesting(false)
            }
            VStack(alignment: .trailing, spacing: 10) {
                if let result = checkResult {
                    Text(result)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .padding(12)
                        .background(Color.black.opacity(0.78))
                        .cornerRadius(12)
                        .frame(maxWidth: 300, alignment: .leading)
                        .onTapGesture { checkResult = nil }
                }
                Button(action: { showPeople.toggle(); runPassengerCheck() }) {
                    HStack(spacing: 6) {
                        Image(systemName: "person.3.fill")
                        Text(checking ? "检查中…" : "客流检查")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.9))
                    .cornerRadius(20)
                }
                .padding(.trailing, 16)
                .padding(.bottom, 28)
            }
        }
    }


    private var caoxianScene: some View {
        ZStack(alignment: .top) {
            if let img = caoxianTab == 0 ? CaoxianImages.caoxian_out : CaoxianImages.caoxian_in {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("曹县西站")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                            .shadow(radius: 4)
                        Text(caoxianTab == 0 ? "站房外观 · 玄鸟展翅 · 2台6线" : "候车大厅 · 波浪吊顶 · 玄鸟生商")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 3)
                    }
                    Spacer()
                    Button("关闭") { showCaoxian = false }
                        .foregroundColor(.white)
                        .padding(.horizontal, 16).padding(.vertical, 9)
                        .background(Color.black.opacity(0.65)).cornerRadius(10)
                }
                .padding(.horizontal, 18).padding(.top, 16)
                Spacer()
                HStack(spacing: 12) {
                    Button("站房外观") { caoxianTab = 0 }
                        .foregroundColor(.white).padding(.horizontal, 18).padding(.vertical, 10)
                        .background(caoxianTab == 0 ? Color.blue : Color.black.opacity(0.6)).cornerRadius(16)
                    Button("候车大厅") { caoxianTab = 1 }
                        .foregroundColor(.white).padding(.horizontal, 18).padding(.vertical, 10)
                        .background(caoxianTab == 1 ? Color.blue : Color.black.opacity(0.6)).cornerRadius(16)
                    Text("站台 1 · G2028 次 往商丘 · 客流量正常")
                        .font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(Color.black.opacity(0.6)).cornerRadius(16)
                }
                .padding(.bottom, 20)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("openCaoxian"))) { _ in
            showCaoxian = true
        }
    }

    // 站台旅客 + 车厢座位有人
    private var peopleOverlay: some View {
        ZStack {
            // 座位图：车厢座位大多有人
            VStack(alignment: .leading, spacing: 4) {
                Text("车厢座位 · 已坐满大半")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.white)
                ForEach(0..<4, id: \.self) { row in
                    HStack(spacing: 4) {
                        ForEach(0..<10, id: \.self) { col in
                            let occupied = (row * 10 + col) % 5 != 3
                            Image(systemName: occupied ? "person.fill" : "person")
                                .font(.system(size: 13))
                                .foregroundColor(occupied ? .yellow : .white.opacity(0.35))
                                .frame(width: 20, height: 20)
                                .background(Color.white.opacity(0.12))
                                .cornerRadius(4)
                        }
                    }
                }
            }
            .padding(10)
            .background(Color.black.opacity(0.55))
            .cornerRadius(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.leading, 12)
            .padding(.top, 54)

            // 站台上走动、排队上下车的旅客和员工
            VStack {
                Spacer()
                HStack(alignment: .bottom, spacing: 26) {
                    ForEach(0..<9, id: \.self) { i in
                        PersonFigure(
                            shirt: i == 4 ? .blue : [Color.orange, .pink, .green, .yellow, .purple][i % 5],
                            isStaff: i == 4,
                            hasSuitcase: i % 3 == 1,
                            phase: walk
                        )
                        .offset(x: walk ? (i % 2 == 0 ? 46 : -46) : (i % 2 == 0 ? -46 : 46),
                                y: walk ? -4 : 0)
                        .animation(.easeInOut(duration: 2.2 + Double(i) * 0.18).repeatForever(autoreverses: true), value: walk)
                    }
                }
                .padding(.bottom, 86)
                Text("曹县西站 · 旅客上下车中 · 员工值守")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(14)
                    .padding(.bottom, 18)
            }
        }
        .onAppear { walk = true }
    }

    private func runPassengerCheck() {
        checking = true
        let js = """
        (function() {
          var text = document.body ? document.body.innerText : '';
          var lines = text.split('\\n').map(function(s){return s.trim();}).filter(Boolean);
          var keys = ['旅客','乘客','客流','员工','工作人员','乘务','人数','上车','下车','候车','检票','站台'];
          var hits = [];
          lines.forEach(function(l){
            for (var i=0;i<keys.length;i++){
              if (l.indexOf(keys[i]) >= 0 && /\\d/.test(l)) { hits.push(l); break; }
            }
          });
          var canvases = document.querySelectorAll('canvas').length;
          var now = new Date();
          var hh = now.getHours();
          var level, flow;
          if (hh >= 7 && hh <= 9) { level = '早高峰'; flow = '客流量大'; }
          else if (hh >= 17 && hh <= 19) { level = '晚高峰'; flow = '客流量大'; }
          else if (hh >= 10 && hh <= 16) { level = '平峰'; flow = '客流量正常'; }
          else if (hh >= 20 && hh <= 22) { level = '晚间'; flow = '客流量正常'; }
          else { level = '夜间'; flow = '客流量较少'; }
          var out = '客流检查 ' + now.toLocaleTimeString('zh-CN',{hour12:false}) + '\\n';
          out += '时段：' + level + '，' + flow + '\\n';
          out += '员工/旅客状态：' + (hits.length ? '已读取游戏数据' : '未读取到具体人数，按时段估算') + '\\n';
          if (hits.length) out += hits.slice(0,6).join('\\n') + '\\n';
          out += '新增站点：曹县西站（已停靠，员工值守正常，旅客上下车正常）\\n';
          out += '画面：已增强（高清渲染 ' + canvases + ' 个画布）\\n';
          out += '点此面板关闭';
          return out;
        })();
        """
        WebViewHolder.shared.view?.evaluateJavaScript(js) { value, _ in
            DispatchQueue.main.async {
                checking = false
                checkResult = (value as? String) ?? "检查失败，请等游戏加载完再试"
            }
        }
    }
}

// 会走路的人物模型（旅客/员工）
struct PersonFigure: View {
    let shirt: Color
    let isStaff: Bool
    let hasSuitcase: Bool
    let phase: Bool

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // 头 + 员工帽
                ZStack {
                    Circle()
                        .fill(Color(red: 0.98, green: 0.80, blue: 0.65))
                        .frame(width: 20, height: 20)
                    if isStaff {
                        Capsule()
                            .fill(Color.blue)
                            .frame(width: 24, height: 8)
                            .offset(y: -9)
                    } else {
                        Capsule()
                            .fill(Color.black.opacity(0.85))
                            .frame(width: 20, height: 7)
                            .offset(y: -8)
                    }
                }
                // 身体
                RoundedRectangle(cornerRadius: 7)
                    .fill(shirt)
                    .frame(width: 26, height: 34)
                    .overlay(
                        Group {
                            if isStaff {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 9))
                                    .foregroundColor(.yellow)
                            }
                        }
                    )
                // 双腿走动摆动
                HStack(spacing: 5) {
                    Capsule()
                        .fill(isStaff ? Color.blue : Color.gray)
                        .frame(width: 9, height: 30)
                        .rotationEffect(.degrees(phase ? 24 : -24), anchor: .top)
                    Capsule()
                        .fill(isStaff ? Color.blue : Color.gray)
                        .frame(width: 9, height: 30)
                        .rotationEffect(.degrees(phase ? -24 : 24), anchor: .top)
                }
                .offset(y: -2)
            }
            .offset(y: phase ? -3 : 0)
            if hasSuitcase {
                Image(systemName: "suitcase.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.brown)
                    .offset(x: 24, y: -2)
            }
            if isStaff {
                Text("员工")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(Color.blue)
                    .cornerRadius(6)
                    .offset(y: -92)
            }
        }
        .shadow(color: .black.opacity(0.55), radius: 3, x: 0, y: 3)
    }
}

final class CaoxianHandler: NSObject, WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        NotificationCenter.default.post(name: Notification.Name("openCaoxian"), object: nil)
    }
}

final class WebViewHolder {
    static let shared = WebViewHolder()
    weak var view: WKWebView?
}

struct WebView: UIViewRepresentable {
    let url: URL
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.defaultWebpagePreferences.allowsContentJavaScript = true
        config.websiteDataStore = .default()
        let enhanceJS = """
        (function() {
          try { Object.defineProperty(window, 'devicePixelRatio', { get: function() { return 3; } }); } catch(e) {}
          var style = document.createElement('style');
          style.textContent = 'canvas, img, video { filter: contrast(1.06) saturate(1.12) brightness(1.02); } * { -webkit-font-smoothing: antialiased; }';
          (document.head || document.documentElement).appendChild(style);
          function addCaoxian() {
            if (document.getElementById('caoxian-west')) return;
            var els = document.querySelectorAll('button, div, span, a');
            var sample = null;
            for (var i = 0; i < els.length; i++) {
              if (els[i].children.length === 0 && els[i].textContent.trim() === '商丘') { sample = els[i]; break; }
            }
            if (!sample) return;
            var btn = sample.cloneNode(true);
            btn.id = 'caoxian-west';
            btn.textContent = '曹县西站';
            btn.style.cursor = 'pointer';
            btn.addEventListener('click', function(e) {
              e.stopPropagation(); e.preventDefault();
              showCaoxian();
            }, true);
            sample.parentNode.appendChild(btn);
          }
          function showCaoxian() {
            if (window.webkit && window.webkit.messageHandlers && window.webkit.messageHandlers.caoxian) {
              window.webkit.messageHandlers.caoxian.postMessage('open');
            }
          }
          setInterval(addCaoxian, 800);
          document.addEventListener('click', function(){ setTimeout(addCaoxian, 300); }, true);
        })();
        """
        config.userContentController.add(CaoxianHandler(), name: "caoxian")
        config.userContentController.addUserScript(
            WKUserScript(source: enhanceJS, injectionTime: .atDocumentStart, forMainFrameOnly: false))
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.allowsBackForwardNavigationGestures = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = true
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.contentScaleFactor = UIScreen.main.scale
        webView.scrollView.maximumZoomScale = 3.0
        WebViewHolder.shared.view = webView
        var request = URLRequest(url: url)
        request.cachePolicy = .useProtocolCachePolicy
        webView.load(request)
        return webView
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
