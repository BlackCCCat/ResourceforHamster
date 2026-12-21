// 汇总普通按键前景、按键对象、长按包装与回车通知的通用生成函数。
// 各键盘只需传入本地数据与尺寸，不在该模块固化具体布局。
local foregroundFactories = (
  local Settings = import '../../Custom.libsonnet';
  local styleFactories = import '../../design/styleFactories.libsonnet';

  local keyMap = {
    q: 'q',
    w: 'w',
    e: 'e',
    r: 'r',
    t: 't',
    y: 'y',
    u: 'u',
    i: 'i',
    o: 'o',
    p: 'p',
    a: 'a',
    s: 's',
    d: 'd',
    f: 'f',
    g: 'g',
    h: 'h',
    j: 'j',
    k: 'k',
    l: 'l',
    ';': ';',
    z: 'z',
    x: 'x',
    c: 'c',
    v: 'v',
    b: 'b',
    n: 'n',
    m: 'm',
  };

  local capKeyMap = {
    q: 'Q',
    w: 'W',
    e: 'E',
    r: 'R',
    t: 'T',
    y: 'Y',
    u: 'U',
    i: 'I',
    o: 'O',
    p: 'P',
    a: 'A',
    s: 'S',
    d: 'D',
    f: 'F',
    g: 'G',
    h: 'H',
    j: 'J',
    k: 'K',
    l: 'L',
    ';': ';',
    z: 'Z',
    x: 'X',
    c: 'C',
    v: 'V',
    b: 'B',
    n: 'N',
    m: 'M',
  };

  local symbolKeyMap = {
    a: '[a]',
    b: '【b】',
    c: '❲c❳',
    d: '〔d〕',
    e: '⟮e⟯',
    f: '⟦f⟧',
    g: '「g」',
    h: '#',
    i: '『i』',
    j: '<j>',
    k: '《k》',
    l: '〈l〉',
    ';': ';',
    m: '‹m›',
    n: '«n»',
    o: '⦅o⦆',
    p: '⦇p⦈',
    q: '(q)',
    r: '〖r〗',
    s: '［s］',
    t: '⟨t⟩',
    u: '〈u〉',
    v: '❰v❱',
    w: '（w）',
    x: '｛x｝',
    y: '⟪y⟫',
    z: '{z}',
  };

  local lowerKeyTextMap(source) = {
    [key]: std.asciiLower(source[key])
    for key in std.objectFields(source)
  };

  local numberTextMap = {
    '0': '0',
    '1': '1',
    '2': '2',
    '3': '3',
    '4': '4',
    '5': '5',
    '6': '6',
    '7': '7',
    '8': '8',
    '9': '9',
  };

  local genPinyinStyles(fontSize, color, theme, center) =
    styleFactories.genTextStates(
      keyMap,
      if Settings.is_letter_capital then capKeyMap else keyMap,
      'ButtonForegroundStyle',
      fontSize['26键字母前景文字大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['26键中文前景偏移']
    ) + styleFactories.genTextStates(
      keyMap,
      symbolKeyMap,
      'ButtonBackslashForegroundStyle',
      fontSize['26键字母前景文字大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['26键中文前景偏移']
    ) + styleFactories.genTextStates(
      keyMap,
      capKeyMap,
      'ButtonUppercasedStateForegroundStyle',
      fontSize['26键字母前景文字大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['26键中文前景偏移']
    );

  local genAlphabeticStyles(fontSize, color, theme, center) =
    styleFactories.genTextStates(
      keyMap,
      lowerKeyTextMap(keyMap),
      'ButtonForegroundStyle',
      fontSize['26键字母前景文字大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['26键中文前景偏移']
    ) + styleFactories.genTextStates(
      keyMap,
      capKeyMap,
      'ButtonUppercasedStateForegroundStyle',
      fontSize['26键字母前景文字大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['26键中文前景偏移']
    );

  local genNumberStyles(fontSize, color, theme, center) =
    styleFactories.genNumberStates(
      'number',
      'ButtonForegroundStyle',
      numberTextMap,
      fontSize['数字键盘数字前景字体大小'],
      color[theme]['按键前景颜色'],
      color[theme]['按键前景颜色'],
      center['数字键盘数字前景偏移']
    );

  {
    makeImageStyle(contentMode, normalFile, highlightFile, normalImage, highlightImage, center, insets):
      styleFactories.makeImageStyle(contentMode, normalFile, highlightFile, normalImage, highlightImage, center, insets),
    makeTextStyle(text, fontSize, normalColor, highlightColor, center):
      styleFactories.makeTextStyle(text, fontSize, normalColor, highlightColor, center),
    genPinyinStyles(fontSize, color, theme, center):
      genPinyinStyles(fontSize, color, theme, center),
    genAlphabeticStyles(fontSize, color, theme, center):
      genAlphabeticStyles(fontSize, color, theme, center),
    genNumberStyles(fontSize, color, theme, center):
      genNumberStyles(fontSize, color, theme, center),
  }
);

local keyObjectFactories = (
  {
    hintStyle(key, backgroundStyle='alphabeticHintBackgroundStyle', enableSwipeUp=true, enableSwipeDown=true, styleName='ButtonHintStyle'):: {
      [key + styleName]: {
        backgroundStyle: backgroundStyle,
        foregroundStyle: key + 'ButtonHintForegroundStyle',
        [if enableSwipeUp then 'swipeUpForegroundStyle']: key + 'ButtonSwipeUpHintForegroundStyle',
        [if enableSwipeDown then 'swipeDownForegroundStyle']: key + 'ButtonSwipeDownHintForegroundStyle',
      },
    },

    hintStyles(keys, backgroundStyle='alphabeticHintBackgroundStyle', enableSwipeUp=true, enableSwipeDown=true, styleName='ButtonHintStyle')::
      std.foldl(
        function(acc, key) acc + self.hintStyle(key, backgroundStyle, enableSwipeUp, enableSwipeDown, styleName),
        keys,
        {}
      ),

    letterButtons(specs, createButton, root):: {
      [spec.key + 'Button']: createButton(
        spec.key,
        spec.size,
        spec.bounds,
        root,
        if std.objectHas(spec, 'isUpper') then spec.isUpper else true
      )
      for spec in specs
    },
  }
);

local returnKeyFactories = (
  {
    makeForeground(styleFactories, theme, color, fontSize, center, text, extra={})::
      styleFactories.makeTextStyle(
        text,
        fontSize['按键前景文字大小'] - 3,
        if std.objectHas(extra, 'normalColor') then extra.normalColor else color[theme]['按键前景颜色'],
        if std.objectHas(extra, 'highlightColor') then extra.highlightColor else color[theme]['按键前景颜色'],
        if std.objectHas(extra, 'center') then extra.center else center['功能键前景文字偏移']
      ) +
      (if std.objectHas(extra, 'insets') then { insets: extra.insets } else {}),

    // 统一回车键的默认样式与宿主指定类型的蓝色状态。
    returnKeyStyles: {
      backgroundStyle: 'systemButtonBackgroundStyle',
      foregroundStyle: 'enterButtonForegroundStyle0',
      states: [
        {
          when: { returnKeyType: spec.types },
          backgroundStyle: 'enterButtonBlueBackgroundStyle',
          foregroundStyle: 'enterButtonForegroundStyle' + spec.suffix,
        }
        for spec in [
          { types: [1, 4], suffix: '14' },
          { types: [6], suffix: '6' },
          { types: [7], suffix: '7' },
          { types: [9], suffix: '9' },
        ]
      ],
    },
  }
);

local keyboardButtonFactories = {
  // 统一生成带大小写状态、上下划动作、长按和状态覆盖的字母类按键。
  createKeyboardButton(context, swipeUp, swipeDown, options):: (
    local swipeUpForeground =
      if std.objectHas(options, 'foregroundSwipeUp') then options.foregroundSwipeUp else swipeUp;
    local swipeDownForeground =
      if std.objectHas(options, 'foregroundSwipeDown') then options.foregroundSwipeDown else swipeDown;
    local buildForegroundNames(key, isUpper) =
      std.filter(
        function(x) x != null,
        [
          key + if isUpper then 'ButtonUppercasedStateForegroundStyle' else 'ButtonForegroundStyle',
          if context.Settings.show_swipe && std.objectHas(swipeUpForeground, key) then key + 'ButtonUpForegroundStyle' else null,
          if context.Settings.show_swipe && std.objectHas(swipeDownForeground, key) then key + 'ButtonDownForegroundStyle' else null,
        ]
      );
    function(key, size, bounds, root, isUpper=true)
      {
        size: size,
        [if bounds != {} then 'bounds']: bounds,
        backgroundStyle: 'alphabeticBackgroundStyle',
        foregroundStyle: buildForegroundNames(key, false),
        [if isUpper || std.length(key) == 1 then 'uppercased']: {
          [if isUpper then 'foregroundStyle']: buildForegroundNames(key, true),
          [if std.length(key) == 1 then 'action']: options.uppercasedActionFactory(key),
        },
        hintStyle: key + 'ButtonHintStyle',
        action: options.actionFactory(key),
        [if std.objectHas(swipeUp, key) then 'swipeUpAction']: swipeUp[key].action,
        [if std.objectHas(swipeDown, key) then 'swipeDownAction']: swipeDown[key].action,
        [if std.objectHas(root, key + 'ButtonHintSymbolsStyle') then 'hintSymbolsStyle']: key + 'ButtonHintSymbolsStyle',
        animation: ['ButtonScaleAnimation'],
      } + (if std.objectHas(options, 'stateOverrides') then options.stateOverrides(key) else {})
  ),
};

foregroundFactories + keyObjectFactories + returnKeyFactories + keyboardButtonFactories
