#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <CommonCrypto/CommonKeyDerivation.h>

// Broker MQTT public de test
static NSString *const kHost = @"broker.emqx.io";
static const NSInteger kPort = 1883;

static NSString *const kHTML =
@"<!doctype html>\n"
@"<html lang=\"fr\"><head><meta charset=\"utf-8\">\n"
@"<meta name=\"viewport\" content=\"width=device-width,initial-scale=1,maximum-scale=1\">\n"
@"<style>\n"
@"body{margin:0;height:100vh;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.6);font-family:-apple-system,sans-serif}\n"
@"form,#mn{background:#fff;border-radius:20px;padding:24px;width:75%;max-width:320px;text-align:center;box-shadow:0 8px 0 #0a6fb8}\n"
@"h1{margin:0 0 6px;color:#0a6fb8;font-size:24px}\n"
@"input,button{box-sizing:border-box;width:100%;padding:12px;margin-top:10px;border-radius:12px;font-size:17px}\n"
@"input{border:2px solid #ccc}button{border:0;background:#ffb800;font-weight:700;color:#222}\n"
@"#s{background:none;color:#0a6fb8;font-size:14px}#m{color:#c00;font-size:14px;min-height:18px;margin:8px 0 0}\n"
@"#mn{display:none}select{width:100%;padding:12px;margin-top:10px;font-size:17px}#x{background:none;color:#0a6fb8;font-size:14px}#gt{white-space:pre-line}\n"
@"#g{display:none;position:fixed;top:0;touch-action:none;text-align:center;color:#fff;font-weight:700;background:rgba(0,0,0,.6);border-radius:12px;padding:14px;width:220px}\n"
@"#g button{background:#fff;color:#000;font-size:16px}\n"
@"</style></head><body>\n"
@"<form id=\"f\">\n"
@"<h1 id=\"t\">Crée ton compte</h1>\n"
@"<input id=\"n\" placeholder=\"Pseudo\" maxlength=\"12\" autocomplete=\"off\" autocapitalize=\"off\">\n"
@"<input id=\"p\" type=\"password\" placeholder=\"Mot de passe\" maxlength=\"64\">\n"
@"<p id=\"m\"></p>\n"
@"<button id=\"b\">Créer et jouer ▶</button>\n"
@"<button type=\"button\" id=\"s\">J’ai déjà un compte</button>\n"
@"</form>\n"
@"<div id=\"mn\"><h1>Menu principal</h1>\n"
@"<select id=\"c\"><option value=\"Jake\">🧢 Jake</option><option value=\"Tricky\">🎀 Tricky</option><option value=\"Fresh\">📻 Fresh</option><option value=\"Yutani\">👽 Yutani</option></select>\n"
@"<button type=\"button\" id=\"j\">Jouer ▶</button>\n"
@"<button type=\"button\" id=\"x\">Fermer</button></div>\n"
@"<div id=\"g\"><div id=\"gt\"></div><button type=\"button\" id=\"q\">Leave</button></div>\n"
@"<script>\n"
@"var login=false;\n"
@"function $(i){return document.getElementById(i)}\n"
@"function showError(x){$('m').textContent=x}\n"
@"function setMode(l){\n"
@"  login=l;\n"
@"  $('t').textContent=l?'Connexion':'Crée ton compte';\n"
@"  $('b').textContent=l?'Se connecter ▶':'Créer et jouer ▶';\n"
@"  $('s').textContent=l?'Créer un compte':'J’ai déjà un compte';\n"
@"  showError('');\n"
@"}\n"
@"function post(m){\n"
@"  var h=window.webkit&&webkit.messageHandlers&&webkit.messageHandlers.account;\n"
@"  if(h)h.postMessage(m);\n"
@"  return !!h;\n"
@"}\n"
@"function showPlay(){\n"
@"  document.activeElement.blur();\n"
@"  $('f').style.display='none';\n"
@"  $('g').style.display='none';\n"
@"  $('mn').style.display='block';\n"
@"  document.body.style.background='rgba(0,0,0,.6)';\n"
@"}\n"
@"var timer;\n"
@"function showSearch(){\n"
@"  $('mn').style.display='none';\n"
@"  document.body.style.background='transparent';\n"
@"  $('gt').textContent='En cours…';\n"
@"  $('q').textContent='Annuler';\n"
@"  $('g').style.display='block';\n"
@"}\n"
@"function found(n){\n"
@"  $('gt').textContent=n;\n"
@"  $('q').textContent='Leave';\n"
@"}\n"
@"function hideGame(){clearTimeout(timer);$('g').style.display='none'}\n"
@"$('j').onclick=function(){\n"
@"  showSearch();\n"
@"  if(!post({mode:'play',c:$('c').value}))timer=setTimeout(function(){found('3 joueurs trouvés !')},2000);\n"
@"};\n"
@"$('q').onclick=function(){hideGame();post({mode:'leave'});showPlay()};\n"
@"$('x').onclick=function(){post({mode:'close'})};\n"
@"$('s').onclick=function(){setMode(!login)};\n"
@"$('f').onsubmit=function(e){\n"
@"  e.preventDefault();\n"
@"  var n=$('n').value.trim(),p=$('p').value;\n"
@"  if(n.length<3)return showError('Pseudo : 3 caractères minimum');\n"
@"  if(p.length<6)return showError('Mot de passe : 6 caractères minimum');\n"
@"  if(!post({mode:login?'login':'register',n:n,p:p}))showPlay(); // aperçu hors du jeu\n"
@"};\n"
@"// aperçu seulement : dans le jeu, le dylib gère le déplacement\n"
@"if(!(window.webkit&&webkit.messageHandlers&&webkit.messageHandlers.account))['g'].forEach(function(i){\n"
@"  var x=0,y=0,a,b;\n"
@"  $(i).addEventListener('touchstart',function(e){a=e.touches[0].clientX-x;b=e.touches[0].clientY-y});\n"
@"  $(i).addEventListener('touchmove',function(e){\n"
@"    e.preventDefault();\n"
@"    x=e.touches[0].clientX-a;y=e.touches[0].clientY-b;\n"
@"    $(i).style.transform='translate('+x+'px,'+y+'px)';\n"
@"  },{passive:false});\n"
@"});\n"
@"</script>\n"
@"</body></html>\n";

// Mot de passe jamais gardé en clair : PBKDF2 + sel
static NSData *SDHash(NSString *pw, NSData *salt) {
    NSData *d = [pw dataUsingEncoding:NSUTF8StringEncoding];
    NSMutableData *out = [NSMutableData dataWithLength:32];
    CCKeyDerivationPBKDF(kCCPBKDF2, d.bytes, d.length, salt.bytes, salt.length, kCCPRFHmacAlgSHA256, 100000, out.mutableBytes, out.length);
    return out;
}

@interface SDuo : NSObject <WKScriptMessageHandler, UIGestureRecognizerDelegate>
@property WKWebView *web;
@property BOOL searching, matched;
@property (weak) UIWindow *win;
@property UIView *box, *track; @property UILabel *label;
@property NSDate *start, *actAt; @property NSInteger lane; @property NSString *act;
@property NSURLSessionStreamTask *task; @property NSMutableData *buf;
@property NSMutableDictionary *players;
@property UIView *tags;
@property NSMutableDictionary *ghosts;
@property NSString *me, *name, *room, *chara;
@property NSInteger ticks; @property BOOL online;
@end

@implementation SDuo
+ (instancetype)shared { static SDuo *s; static dispatch_once_t o; dispatch_once(&o, ^{ s = [SDuo new]; }); return s; }

- (NSString *)topic { return [@"subwayduo/v1/" stringByAppendingString:self.room]; }

- (void)addString:(NSString *)s to:(NSMutableData *)d {
    NSData *b = [s dataUsingEncoding:NSUTF8StringEncoding];
    uint8_t l[2] = { (uint8_t)(b.length >> 8), (uint8_t)b.length };
    [d appendBytes:l length:2]; [d appendData:b];
}

- (void)send:(uint8_t)type body:(NSData *)body {
    NSMutableData *p = [NSMutableData dataWithBytes:&type length:1];
    NSUInteger n = body.length;
    do { uint8_t x = n % 128; n /= 128; if (n) x |= 128; [p appendBytes:&x length:1]; } while (n);
    if (body) [p appendData:body];
    [self.task writeData:p timeout:10 completionHandler:^(NSError *e) {}];
}

- (void)connect {
    [self.task cancel];
    self.online = NO; self.buf = [NSMutableData data];
    self.task = [NSURLSession.sharedSession streamTaskWithHostName:kHost port:kPort];
    [self.task resume];
    NSMutableData *c = [NSMutableData data];
    [self addString:@"MQTT" to:c];
    uint8_t h[4] = {4, 2, 0, 60}; [c appendBytes:h length:4];
    [self addString:self.me to:c];
    [self send:0x10 body:c];
    [self read:self.task];
}

- (void)read:(NSURLSessionStreamTask *)t {
    [t readDataOfMinLength:1 maxLength:4096 timeout:120 completionHandler:^(NSData *d, BOOL eof, NSError *e) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (t != self.task) return;
            if (e || eof) {
                self.online = NO;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
                    if (t == self.task) [self connect];
                });
                return;
            }
            [self.buf appendData:d];
            [self parse];
            [self read:t];
        });
    }];
}

- (void)parse {
    while (self.buf.length >= 2) {
        const uint8_t *b = self.buf.bytes;
        NSUInteger len = 0, mul = 1, i = 1; uint8_t x;
        do {
            if (i >= self.buf.length) return;
            x = b[i++]; len += (x & 127) * mul; mul *= 128;
        } while ((x & 128) && i < 5);
        if (len > 65536) { [self connect]; return; }
        if (self.buf.length < i + len) return;
        int type = b[0] >> 4;
        if (type == 2) { // CONNACK -> abonnement au salon
            self.online = YES;
            NSMutableData *s = [NSMutableData data];
            uint8_t pid[2] = {0, 1}; [s appendBytes:pid length:2];
            [self addString:self.topic to:s];
            uint8_t q = 0; [s appendBytes:&q length:1];
            [self send:0x82 body:s];
        } else if (type == 3 && len >= 2) {
            NSUInteger tl = (b[i] << 8) | b[i + 1];
            if (tl + 2 <= len) [self receive:[self.buf subdataWithRange:NSMakeRange(i + 2 + tl, len - 2 - tl)]];
        }
        [self.buf replaceBytesInRange:NSMakeRange(0, i + len) withBytes:NULL length:0];
    }
}

- (void)receive:(NSData *)d {
    NSDictionary *m = [NSJSONSerialization JSONObjectWithData:d options:0 error:nil];
    if (![m isKindOfClass:NSDictionary.class]) return;
    NSString *i = m[@"id"], *n = m[@"n"]; NSNumber *s = m[@"s"], *r = m[@"r"]; NSString *ch = m[@"c"];
    if (![ch isKindOfClass:NSString.class]) ch = @"?";
    if (![i isKindOfClass:NSString.class] || ![n isKindOfClass:NSString.class] ||
        ![s isKindOfClass:NSNumber.class] || ![r isKindOfClass:NSNumber.class]) return;
    if ([i isEqualToString:self.me] || (self.players.count >= 8 && !self.players[i])) return;
    self.players[i] = @{ @"n": [n substringToIndex:MIN(n.length, 12)], @"c": [ch substringToIndex:MIN(ch.length, 8)], @"s": s, @"r": r,
        @"l": @([m[@"l"] isKindOfClass:NSNumber.class] ? MAX(0, MIN(2, [m[@"l"] integerValue])) : 1),
        @"a": [m[@"a"] isKindOfClass:NSString.class] ? m[@"a"] : @"", @"at": NSDate.date };
    [self showTags]; // mouvement visible tout de suite
    if (self.searching || self.matched) {
        self.searching = NO; self.matched = YES;
        [self refreshFound];
    }
}

// liste des adversaires et de leur personnage dans le cadre
- (void)refreshFound {
    NSMutableString *t = [NSMutableString stringWithFormat:@"%lu joueurs trouvés !", (unsigned long)self.players.count + 1];
    for (NSDictionary *q in self.players.allValues) [t appendFormat:@"\n%@ %@ (%@)", [self icon:q[@"c"]], q[@"n"], q[@"c"]];
    // JSON : un pseudo reçu du réseau ne peut pas injecter de script
    NSData *j = [NSJSONSerialization dataWithJSONObject:@[t] options:0 error:nil];
    NSString *a = [[NSString alloc] initWithData:j encoding:NSUTF8StringEncoding];
    [self.web evaluateJavaScript:[NSString stringWithFormat:@"found(%@[0])", a] completionHandler:nil];
    [self smallWeb];
}

- (NSString *)icon:(NSString *)c {
    NSDictionary *d = @{ @"Jake": @"🧢", @"Tricky": @"🎀", @"Fresh": @"📻", @"Yutani": @"👽" };
    return d[c] ?: @"👤";
}

- (void)smallWeb {
    CGSize s = self.web.superview.bounds.size;
    CGFloat h = 120 + (self.matched ? 22 * self.players.count : 0);
    CGRect f = self.web.frame;
    if (f.size.width >= s.width) f.origin = CGPointMake((s.width - 248) / 2, 60);
    f.size = CGSizeMake(248, h);
    self.web.autoresizingMask = UIViewAutoresizingNone;
    self.web.frame = f;
}

- (void)bigWeb {
    self.web.frame = self.web.superview.bounds;
    self.web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
}

// les adversaires courent par-dessus le jeu : devant = plus haut et plus petit, derrière = plus bas
- (void)showTags {
    UIWindow *w = self.win;
    if (!self.tags) {
        self.tags = [UIView new];
        self.tags.userInteractionEnabled = NO; // le jeu reste jouable
        self.ghosts = [NSMutableDictionary dictionary];
    }
    if (self.tags.superview != w) [w addSubview:self.tags];
    if (self.web) [w bringSubviewToFront:self.web];
    if (self.box) [w bringSubviewToFront:self.box];
    self.tags.frame = w.bounds;
    CGSize sz = w.bounds.size;
    NSMutableSet *seen = [NSMutableSet set];
    for (NSString *k in self.players) {
        NSDictionary *q = self.players[k];
        NSInteger gap = [q[@"s"] integerValue] - [self myTime];
        if (!self.start || ![q[@"r"] boolValue] || gap > 10 || gap < -4 || -[q[@"at"] timeIntervalSinceNow] > 6) continue;
        [seen addObject:k];
        UILabel *g = self.ghosts[k];
        BOOL isNew = !g;
        if (isNew) {
            g = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 140, 110)];
            g.numberOfLines = 2; g.textAlignment = NSTextAlignmentCenter;
            g.textColor = UIColor.whiteColor;
            g.shadowColor = UIColor.blackColor; g.shadowOffset = CGSizeMake(1, 1);
            self.ghosts[k] = g;
            [self.tags addSubview:g];
        }
        NSMutableAttributedString *t = [[NSMutableAttributedString alloc] initWithString:[q[@"n"] stringByAppendingString:@"\n"] attributes:@{ NSFontAttributeName: [UIFont boldSystemFontOfSize:15] }];
        [t appendAttributedString:[[NSAttributedString alloc] initWithString:[[self icon:q[@"c"]] stringByAppendingString:@"🏃"] attributes:@{ NSFontAttributeName: [UIFont systemFontOfSize:46] }]];
        g.attributedText = t;
        g.textAlignment = NSTextAlignmentCenter;
        // perspective vers l'horizon
        CGFloat far = MAX(-0.4, MIN(1.0, gap / 10.0));
        CGFloat width = 1.0 - 0.65 * far;
        CGFloat x = sz.width / 2 + ([q[@"l"] integerValue] - 1) * sz.width * 0.28 * width;
        CGFloat y = sz.height * (0.70 - 0.30 * far);
        if (gap == 0 && [q[@"l"] integerValue] == self.lane) x += 60; // ne pas cacher mon perso
        BOOL roll = [q[@"a"] isEqualToString:@"s"];
        if ([q[@"a"] isEqualToString:@"j"]) y -= 70 * width;
        CGFloat z = MAX(0.4, MIN(1.3, width));
        void (^move)(void) = ^{
            g.center = CGPointMake(x, y);
            g.transform = CGAffineTransformMakeScale(z, roll ? z * 0.55 : z);
        };
        if (isNew) move();
        else [UIView animateWithDuration:0.2 animations:move];
    }
    for (NSString *k in self.ghosts.allKeys)
        if (![seen containsObject:k]) { [self.ghosts[k] removeFromSuperview]; [self.ghosts removeObjectForKey:k]; }
}

- (NSInteger)myTime { return self.start ? (NSInteger)(-self.start.timeIntervalSinceNow) : 0; }

// envoie mon état : temps, voie et mouvement
- (void)publish {
    if (!self.room || !self.online) return;
    BOOL moving = self.actAt && -self.actAt.timeIntervalSinceNow < 0.8;
    NSData *j = [NSJSONSerialization dataWithJSONObject:@{ @"id": self.me, @"n": self.name ?: @"Joueur", @"c": self.chara, @"s": @([self myTime]), @"r": @(self.start != nil), @"l": @(self.lane), @"a": moving ? self.act : @"" } options:0 error:nil];
    NSMutableData *p = [NSMutableData data];
    [self addString:self.topic to:p]; [p appendData:j];
    [self send:0x30 body:p];
}

- (void)tick {
    self.ticks++;
    [self publish];
    if (self.room && self.online && self.ticks % 30 == 0) [self send:0xC0 body:nil];
    for (NSString *k in self.players.allKeys) // parti depuis 20 s : on libère la place
        if (-[self.players[k][@"at"] timeIntervalSinceNow] > 20) [self.players removeObjectForKey:k];
    [self showTags];
    [self refreshBox];
    if (self.matched) [self refreshFound];
}

- (void)refreshBox {
    self.box.hidden = !self.room;
    if (!self.room) return;
    NSMutableString *t = [NSMutableString stringWithFormat:@"Salon %@ %@\nMoi : %@ %lds", self.room, self.online ? @"🟢" : @"🔴", [self icon:self.chara], (long)[self myTime]];
    for (NSDictionary *q in self.players.allValues)
        [t appendFormat:@"\n%@ %@ : %@s", [self icon:q[@"c"]], q[@"n"], q[@"s"]];
    self.label.text = t;
    CGFloat lh = 17 * (2 + self.players.count) + 6;
    self.label.frame = CGRectMake(8, 4, 164, lh);
    self.track.frame = CGRectMake(8, lh + 8, 164, 110);
    self.box.bounds = CGRectMake(0, 0, 180, lh + 124);
    [self refreshTrack];
}

- (void)runner:(NSString *)icon name:(NSString *)name lane:(NSInteger)lane y:(CGFloat)y act:(NSString *)act {
    BOOL jump = [act isEqualToString:@"j"], roll = [act isEqualToString:@"s"];
    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(lane * 55, y - (jump ? 14 : 0), 54, 36)];
    l.numberOfLines = 2; l.textAlignment = NSTextAlignmentCenter;
    l.textColor = UIColor.whiteColor; l.font = [UIFont boldSystemFontOfSize:10];
    l.text = [NSString stringWithFormat:@"%@\n%@", name, icon];
    if (roll) l.transform = CGAffineTransformMakeScale(1, 0.6);
    [self.track addSubview:l];
}

// mini-piste : devant = plus haut, trop loin = invisible
- (void)refreshTrack {
    for (UIView *v in self.track.subviews.copy) [v removeFromSuperview];
    [self runner:[self icon:self.chara] name:@"Moi" lane:self.lane y:70 act:(self.actAt && -self.actAt.timeIntervalSinceNow < 0.8) ? self.act : @""];
    for (NSDictionary *q in self.players.allValues) {
        NSInteger gap = [q[@"s"] integerValue] - [self myTime];
        if (![q[@"r"] boolValue] || !self.start || gap > 10 || gap < -5 || -[q[@"at"] timeIntervalSinceNow] > 6) continue;
        [self runner:[self icon:q[@"c"]] name:q[@"n"] lane:[q[@"l"] integerValue] y:70 - gap * 7 act:q[@"a"]];
    }
}

// mes glissements, sans bloquer ceux du jeu
- (void)swipe:(UISwipeGestureRecognizer *)g {
    if (!self.room) return;
    if (!self.start) { self.start = NSDate.date; self.lane = 1; }
    UISwipeGestureRecognizerDirection d = g.direction;
    if (d == UISwipeGestureRecognizerDirectionLeft) self.lane = MAX(0, self.lane - 1);
    if (d == UISwipeGestureRecognizerDirectionRight) self.lane = MIN(2, self.lane + 1);
    self.act = d == UISwipeGestureRecognizerDirectionUp ? @"j" : (d == UISwipeGestureRecognizerDirectionDown ? @"s" : @"");
    self.actAt = NSDate.date;
    [self publish];
    [self refreshBox];
    [self showTags];
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)a shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)b { return YES; }

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)g shouldReceiveTouch:(UITouch *)t {
    return !(self.box && [t.view isDescendantOfView:self.box]) && !(self.web && [t.view isDescendantOfView:self.web]);
}

- (void)dragBox:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.box.superview];
    self.box.center = CGPointMake(self.box.center.x + p.x, self.box.center.y + p.y);
    [g setTranslation:CGPointZero inView:self.box.superview];
}

- (void)pinchBox:(UIPinchGestureRecognizer *)g {
    CGFloat k = MAX(0.5, MIN(2.0, self.box.transform.a * g.scale));
    self.box.transform = CGAffineTransformMakeScale(k, k);
    g.scale = 1;
}

// deux touches sur le cadre = mort, le chrono repart à zéro
- (void)resetRun {
    self.start = nil; self.lane = 1;
    [self publish];
    [self refreshBox];
}

- (void)dragWeb:(UIPanGestureRecognizer *)g {
    UIView *v = g.view, *w = v.superview;
    if (v.bounds.size.width >= w.bounds.size.width) return; // écran de connexion fixe
    CGPoint t = [g translationInView:w];
    v.center = CGPointMake(MIN(MAX(v.center.x + t.x, 0), w.bounds.size.width), MIN(MAX(v.center.y + t.y, 0), w.bounds.size.height));
    [g setTranslation:CGPointZero inView:w];
}

- (void)closeWeb {
    [self.web.configuration.userContentController removeScriptMessageHandlerForName:@"account"];
    [self.web removeFromSuperview];
    self.web = nil;
}

- (void)leave {
    self.searching = NO; self.matched = NO;
    [self.task cancel]; self.task = nil; self.online = NO; self.room = nil;
    [self.players removeAllObjects];
    self.start = nil; self.lane = 1; self.box.hidden = YES;
}

- (void)showAccount:(UIWindow *)w {
    [self closeWeb];
    WKWebViewConfiguration *c = [WKWebViewConfiguration new];
    [c.userContentController addScriptMessageHandler:self name:@"account"];
    self.web = [[WKWebView alloc] initWithFrame:w.bounds configuration:c];
    self.web.opaque = NO;
    self.web.backgroundColor = UIColor.clearColor;
    self.web.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.web.scrollView.scrollEnabled = NO;
    [self.web addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragWeb:)]];
    NSString *html = kHTML;
    if ([NSUserDefaults.standardUserDefaults boolForKey:@"sd_logged"]) // déjà connecté : menu principal
        html = [html stringByAppendingFormat:@"<script>$('c').value='%@';showPlay()</script>", self.chara];
    [self.web loadHTMLString:html baseURL:nil];
    [w addSubview:self.web];
}

- (void)userContentController:(WKUserContentController *)u didReceiveScriptMessage:(WKScriptMessage *)m {
    NSDictionary *b = m.body;
    if (![b isKindOfClass:NSDictionary.class]) return;
    if ([b[@"mode"] isEqual:@"play"]) {
        NSString *ch = b[@"c"];
        if ([@[@"Jake", @"Tricky", @"Fresh", @"Yutani"] containsObject:ch]) {
            self.chara = ch;
            [NSUserDefaults.standardUserDefaults setObject:ch forKey:@"sd_char"];
        }
        if (!self.room) self.room = @"AMIS"; // salon par défaut
        [self.players removeAllObjects];
        self.searching = YES;
        self.matched = NO;
        [self connect];
        [self smallWeb];
        return;
    }
    if ([b[@"mode"] isEqual:@"leave"]) {
        [self leave];
        [self bigWeb];
        return;
    }
    if ([b[@"mode"] isEqual:@"close"]) {
        [self closeWeb];
        return;
    }
    NSString *n = b[@"n"], *pw = b[@"p"];
    if (![n isKindOfClass:NSString.class] || ![pw isKindOfClass:NSString.class]) return;
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults;
    NSData *hash = [d dataForKey:@"sd_hash"], *salt = [d dataForKey:@"sd_salt"];
    if ([b[@"mode"] isEqual:@"login"]) {
        if (!hash || ![n isEqualToString:[d stringForKey:@"sd_name"]] || ![SDHash(pw, salt) isEqualToData:hash]) {
            [self.web evaluateJavaScript:@"showError('Pseudo ou mot de passe incorrect')" completionHandler:nil];
            return;
        }
    } else {
        if (hash) {
            [self.web evaluateJavaScript:@"showError('Un compte existe déjà : connecte-toi')" completionHandler:nil];
            return;
        }
        uuid_t u; [NSUUID.UUID getUUIDBytes:u];
        salt = [NSData dataWithBytes:u length:16];
        [d setObject:salt forKey:@"sd_salt"];
        [d setObject:SDHash(pw, salt) forKey:@"sd_hash"];
        [d setObject:n forKey:@"sd_name"];
    }
    [d setBool:YES forKey:@"sd_logged"];
    self.name = n;
    [self.web evaluateJavaScript:@"showPlay()" completionHandler:nil];
}

- (void)install {
    UIWindow *w = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class])
            for (UIWindow *x in ((UIWindowScene *)s).windows) if (x.isKeyWindow) w = x;
    // anciennes versions Unity sans UIScene
    if (!w) w = UIApplication.sharedApplication.keyWindow;
    if (!w) w = UIApplication.sharedApplication.windows.firstObject;
    if (!w) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [self install]; });
        return;
    }
    self.me = [@"sd" stringByAppendingString:[NSUUID.UUID.UUIDString substringToIndex:8]];
    self.players = [NSMutableDictionary dictionary];
    self.win = w;
    self.lane = 1;
    self.box = [[UIView alloc] initWithFrame:CGRectMake(10, 120, 180, 180)];
    self.box.backgroundColor = [UIColor colorWithWhite:0 alpha:0.65];
    self.box.layer.cornerRadius = 10; self.box.hidden = YES;
    self.label = [UILabel new];
    self.label.textColor = UIColor.whiteColor; self.label.font = [UIFont boldSystemFontOfSize:12];
    self.label.numberOfLines = 0;
    self.track = [UIView new];
    self.track.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
    self.track.clipsToBounds = YES;
    [self.box addSubview:self.label]; [self.box addSubview:self.track];
    [self.box addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragBox:)]];
    [self.box addGestureRecognizer:[[UIPinchGestureRecognizer alloc] initWithTarget:self action:@selector(pinchBox:)]];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(resetRun)];
    tap.numberOfTapsRequired = 2;
    [self.box addGestureRecognizer:tap];
    for (NSNumber *d in @[@(UISwipeGestureRecognizerDirectionLeft), @(UISwipeGestureRecognizerDirectionRight), @(UISwipeGestureRecognizerDirectionUp), @(UISwipeGestureRecognizerDirectionDown)]) {
        UISwipeGestureRecognizer *g = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(swipe:)];
        g.direction = d.unsignedIntegerValue;
        g.cancelsTouchesInView = NO; g.delaysTouchesEnded = NO; g.delegate = self;
        [w addGestureRecognizer:g];
    }
    [w addSubview:self.box];
    self.name = [NSUserDefaults.standardUserDefaults stringForKey:@"sd_name"];
    NSString *saved = [NSUserDefaults.standardUserDefaults stringForKey:@"sd_char"];
    self.chara = [@[@"Jake", @"Tricky", @"Fresh", @"Yutani"] containsObject:saved] ? saved : @"Jake";
    [self showAccount:w];
    [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(tick) userInfo:nil repeats:YES];
}
@end

__attribute__((constructor)) static void SDInit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 4 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [[SDuo shared] install]; });
}
