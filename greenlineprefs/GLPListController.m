#import <UIKit/UIKit.h>
#import <Preferences/PSListController.h>
#import <Preferences/PSSpecifier.h>

static NSString *const kPrefsFile = @"/var/jb/var/mobile/Library/Preferences/com.olegmmg.greenlineprefs.plist";
static NSString *const kReloadNotif = @"com.olegmmg.greenlineprefs/ReloadPrefs";

static NSMutableDictionary *LoadPrefsDict(void) {
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithContentsOfFile:kPrefsFile];
    return dict ?: [NSMutableDictionary dictionary];
}

static void SavePrefsDict(NSMutableDictionary *dict) {
    [dict writeToFile:kPrefsFile atomically:YES];
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge CFStringRef)kReloadNotif, NULL, NULL, YES);
}

#pragma mark - Окно добавления линии

@interface GLPAddLineVC : UIViewController
@property (nonatomic, copy) void (^onSave)(NSDictionary *lineData);
@property (nonatomic, strong) UISegmentedControl *colorControl;
@property (nonatomic, strong) UISlider *xSlider;
@property (nonatomic, strong) UISlider *wSlider;
@property (nonatomic, strong) UILabel *xLabel;
@property (nonatomic, strong) UILabel *wLabel;
@end

@implementation GLPAddLineVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.title = @"Новая линия";

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Отмена" style:UIBarButtonItemStylePlain target:self action:@selector(cancelTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Добавить" style:UIBarButtonItemStyleDone target:self action:@selector(saveTapped)];

    CGFloat y = 110;
    CGFloat w = self.view.bounds.size.width - 40;

    UILabel *cTitle = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    cTitle.text = @"Цвет линии:";
    cTitle.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:cTitle];
    y += 30;

    self.colorControl = [[UISegmentedControl alloc] initWithItems:@[@"Зелёный", @"Розовый", @"Белый", @"Голубой"]];
    self.colorControl.frame = CGRectMake(20, y, w, 34);
    self.colorControl.selectedSegmentIndex = 0;
    [self.view addSubview:self.colorControl];
    y += 55;

    self.xLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    self.xLabel.text = @"Позиция X: 187 pt";
    self.xLabel.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.xLabel];
    y += 30;

    self.xSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, y, w, 30)];
    self.xSlider.minimumValue = 0.0;
    self.xSlider.maximumValue = 375.0;
    self.xSlider.value = 187.0;
    [self.xSlider addTarget:self action:@selector(slidersChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.xSlider];
    y += 55;

    self.wLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    self.wLabel.text = @"Ширина: 3.5 pt";
    self.wLabel.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.wLabel];
    y += 30;

    self.wSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, y, w, 30)];
    self.wSlider.minimumValue = 0.5;
    self.wSlider.maximumValue = 20.0;
    self.wSlider.value = 3.5;
    [self.wSlider addTarget:self action:@selector(slidersChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.wSlider];
}

- (void)slidersChanged {
    self.xLabel.text = [NSString stringWithFormat:@"Позиция X: %.0f pt", self.xSlider.value];
    self.wLabel.text = [NSString stringWithFormat:@"Ширина: %.1f pt", self.wSlider.value];
}

- (void)cancelTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)saveTapped {
    NSArray *keys = @[@"green", @"pink", @"white", @"cyan"];
    NSString *colorKey = keys[self.colorControl.selectedSegmentIndex];
    NSDictionary *data = @{
        @"color": colorKey,
        @"x": @(roundf(self.xSlider.value)),
        @"width": @(roundf(self.wSlider.value * 10.0) / 10.0)
    };
    if (self.onSave) self.onSave(data);
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

#pragma mark - Окно добавления пятна

@interface GLPAddSpotVC : UIViewController
@property (nonatomic, copy) void (^onSave)(NSDictionary *spotData);
@property (nonatomic, strong) UISlider *xSlider;
@property (nonatomic, strong) UISlider *ySlider;
@property (nonatomic, strong) UISlider *rSlider;
@property (nonatomic, strong) UILabel *xLabel;
@property (nonatomic, strong) UILabel *yLabel;
@property (nonatomic, strong) UILabel *rLabel;
@end

@implementation GLPAddSpotVC

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.title = @"Новое пятно OLED";

    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Отмена" style:UIBarButtonItemStylePlain target:self action:@selector(cancelTapped)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Добавить" style:UIBarButtonItemStyleDone target:self action:@selector(saveTapped)];

    CGFloat y = 110;
    CGFloat w = self.view.bounds.size.width - 40;

    self.xLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    self.xLabel.text = @"Позиция X: 350 pt";
    self.xLabel.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.xLabel];
    y += 30;

    self.xSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, y, w, 30)];
    self.xSlider.minimumValue = 0.0;
    self.xSlider.maximumValue = 375.0;
    self.xSlider.value = 350.0;
    [self.xSlider addTarget:self action:@selector(slidersChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.xSlider];
    y += 55;

    self.yLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    self.yLabel.text = @"Позиция Y: 500 pt";
    self.yLabel.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.yLabel];
    y += 30;

    self.ySlider = [[UISlider alloc] initWithFrame:CGRectMake(20, y, w, 30)];
    self.ySlider.minimumValue = 0.0;
    self.ySlider.maximumValue = 812.0;
    self.ySlider.value = 500.0;
    [self.ySlider addTarget:self action:@selector(slidersChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.ySlider];
    y += 55;

    self.rLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, y, w, 24)];
    self.rLabel.text = @"Радиус пятна: 28 pt";
    self.rLabel.font = [UIFont boldSystemFontOfSize:15];
    [self.view addSubview:self.rLabel];
    y += 30;

    self.rSlider = [[UISlider alloc] initWithFrame:CGRectMake(20, y, w, 30)];
    self.rSlider.minimumValue = 5.0;
    self.rSlider.maximumValue = 100.0;
    self.rSlider.value = 28.0;
    [self.rSlider addTarget:self action:@selector(slidersChanged) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:self.rSlider];
}

- (void)slidersChanged {
    self.xLabel.text = [NSString stringWithFormat:@"Позиция X: %.0f pt", self.xSlider.value];
    self.yLabel.text = [NSString stringWithFormat:@"Позиция Y: %.0f pt", self.ySlider.value];
    self.rLabel.text = [NSString stringWithFormat:@"Радиус пятна: %.0f pt", self.rSlider.value];
}

- (void)cancelTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)saveTapped {
    NSDictionary *data = @{
        @"x": @(roundf(self.xSlider.value)),
        @"y": @(roundf(self.ySlider.value)),
        @"radius": @(roundf(self.rSlider.value))
    };
    if (self.onSave) self.onSave(data);
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

#pragma mark - Главный контроллер настроек

@interface GLPListController : PSListController
@end

@implementation GLPListController

- (NSString *)colorDisplayName:(NSString *)key {
    if ([key isEqualToString:@"pink"]) return @"Розовая";
    if ([key isEqualToString:@"white"]) return @"Белая";
    if ([key isEqualToString:@"cyan"]) return @"Голубая";
    return @"Зелёная";
}

- (NSArray *)specifiers {
    if (!_specifiers) {
        NSMutableArray *specs = [[self loadSpecifiersFromPlistName:@"Root" target:self] mutableCopy];
        NSDictionary *prefs = LoadPrefsDict();

        PSSpecifier *linesGroup = [PSSpecifier preferenceSpecifierNamed:@"Проф. настройка: Линии" target:self set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
        [specs addObject:linesGroup];

        PSSpecifier *addLineBtn = [PSSpecifier preferenceSpecifierNamed:@"+ Добавить линию" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        addLineBtn->action = @selector(openAddLine);
        [specs addObject:addLineBtn];

        NSArray *customLines = prefs[@"customLines"] ?: [NSArray array];
        for (NSInteger i = 0; i < customLines.count; i++) {
            NSDictionary *item = customLines[i];
            NSString *title = [NSString stringWithFormat:@"%@ • X: %@ • %@ pt", [self colorDisplayName:item[@"color"]], item[@"x"], item[@"width"]];
            PSSpecifier *lineSpec = [PSSpecifier preferenceSpecifierNamed:title target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
            lineSpec->action = @selector(manageCustomLine:);
            [lineSpec setProperty:@(i) forKey:@"itemIndex"];
            [specs addObject:lineSpec];
        }

        PSSpecifier *spotsGroup = [PSSpecifier preferenceSpecifierNamed:@"Проф. настройка: Чёрные пятна" target:self set:nil get:nil detail:nil cell:PSGroupCell edit:nil];
        [spotsGroup setProperty:@"Нажмите на созданную линию или пятно, чтобы удалить." forKey:@"footerText"];
        [specs addObject:spotsGroup];

        PSSpecifier *addSpotBtn = [PSSpecifier preferenceSpecifierNamed:@"+ Добавить чёрное пятно" target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
        addSpotBtn->action = @selector(openAddSpot);
        [specs addObject:addSpotBtn];

        NSArray *customSpots = prefs[@"customSpots"] ?: [NSArray array];
        for (NSInteger i = 0; i < customSpots.count; i++) {
            NSDictionary *item = customSpots[i];
            NSString *title = [NSString stringWithFormat:@"Пятно #%ld • X:%@ Y:%@ • R:%@", (long)(i + 1), item[@"x"], item[@"y"], item[@"radius"]];
            PSSpecifier *spotSpec = [PSSpecifier preferenceSpecifierNamed:title target:self set:nil get:nil detail:nil cell:PSButtonCell edit:nil];
            spotSpec->action = @selector(manageCustomSpot:);
            [spotSpec setProperty:@(i) forKey:@"itemIndex"];
            [specs addObject:spotSpec];
        }

        _specifiers = specs;
    }
    return _specifiers;
}

- (void)openAddLine {
    GLPAddLineVC *vc = [[GLPAddLineVC alloc] init];
    __weak typeof(self) weakSelf = self;
    vc.onSave = ^(NSDictionary *lineData) {
        NSMutableDictionary *prefs = LoadPrefsDict();
        NSMutableArray *lines = [prefs[@"customLines"] mutableCopy] ?: [NSMutableArray array];
        [lines addObject:lineData];
        prefs[@"customLines"] = lines;
        SavePrefsDict(prefs);
        [weakSelf reloadSpecifiers];
    };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)openAddSpot {
    GLPAddSpotVC *vc = [[GLPAddSpotVC alloc] init];
    __weak typeof(self) weakSelf = self;
    vc.onSave = ^(NSDictionary *spotData) {
        NSMutableDictionary *prefs = LoadPrefsDict();
        NSMutableArray *spots = [prefs[@"customSpots"] mutableCopy] ?: [NSMutableArray array];
        [spots addObject:spotData];
        prefs[@"customSpots"] = spots;
        SavePrefsDict(prefs);
        [weakSelf reloadSpecifiers];
    };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    [self presentViewController:nav animated:YES completion:nil];
}

- (void)manageCustomLine:(PSSpecifier *)specifier {
    NSInteger idx = [[specifier propertyForKey:@"itemIndex"] integerValue];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Удалить эту линию?" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [alert addAction:[UIAlertAction actionWithTitle:@"Удалить" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        NSMutableDictionary *prefs = LoadPrefsDict();
        NSMutableArray *lines = [prefs[@"customLines"] mutableCopy];
        if (idx >= 0 && idx < lines.count) {
            [lines removeObjectAtIndex:idx];
            prefs[@"customLines"] = lines;
            SavePrefsDict(prefs);
            [self reloadSpecifiers];
        }
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)manageCustomSpot:(PSSpecifier *)specifier {
    NSInteger idx = [[specifier propertyForKey:@"itemIndex"] integerValue];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Удалить это пятно?" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [alert addAction:[UIAlertAction actionWithTitle:@"Удалить" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        NSMutableDictionary *prefs = LoadPrefsDict();
        NSMutableArray *spots = [prefs[@"customSpots"] mutableCopy];
        if (idx >= 0 && idx < spots.count) {
            [spots removeObjectAtIndex:idx];
            prefs[@"customSpots"] = spots;
            SavePrefsDict(prefs);
            [self reloadSpecifiers];
        }
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSMutableDictionary *settings = LoadPrefsDict();
    return settings[specifier.properties[@"key"]] ?: specifier.properties[@"default"];
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSMutableDictionary *settings = LoadPrefsDict();
    settings[specifier.properties[@"key"]] = value;
    SavePrefsDict(settings);
}

@end


