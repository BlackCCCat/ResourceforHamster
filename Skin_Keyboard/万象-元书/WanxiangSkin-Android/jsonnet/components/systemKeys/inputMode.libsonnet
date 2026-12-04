// 汇总 Shift 状态键与中英切换键，统一维护输入模式相关系统键。
local editing = import './editing.libsonnet';

local shiftPreeditSwipeActions(Settings) = {
  swipeUpAction: {
    character: if Settings.keyboard_layout == 26 && Settings.shift_config.preedit_swipeup_action == '辅助筛选' then '`' else "'",
  },
  swipeDownAction: {
    character: if std.get(Settings.shift_config, 'preedit_swipedown_action', '分词') == '辅助筛选' then '`' else "'",
  },
};

local shiftModule = (
  local styleFactories = import '../../design/styleFactories.libsonnet';

  {
    build(theme, orientation, keyboardLayout, Settings, color, fontSize, createButton, baseHintStyles)::
      local makeShiftForegroundStyle(systemImageName) =
        // 生成 Shift 各状态的系统图标前景。
        styleFactories.makeSystemImageStyle(
          systemImageName,
          fontSize['按键前景文字大小'],
          color[theme]['按键前景颜色'],
          color[theme]['按键前景颜色'],
          {}
        );
      {
        shiftButton: createButton(
          'shift',
          if orientation == 'portrait' then
            keyboardLayout['竖屏按键尺寸']['shift键size']
          else
            keyboardLayout['横屏按键尺寸']['shift键size'],
          {},
          baseHintStyles,
          false
        ) + {
          backgroundStyle: 'systemButtonBackgroundStyle',
          action: 'shift',
          capsLocked: { foregroundStyle: 'shiftButtonCapsLockedForegroundStyle' },
          uppercased: { foregroundStyle: 'shiftButtonUppercasedForegroundStyle' },
          [if Settings.shift_config.enable_preedit then 'preediting']: {
            foregroundStyle: 'shiftButtonPreeditForegroundStyle',
            action: Settings.shift_config.preedit_action,
          } + shiftPreeditSwipeActions(Settings),
        },
        shiftButtonPreeditForegroundStyle:
          // 生成 Shift 预编辑图标前景。
          makeShiftForegroundStyle(
            if Settings.shift_config.preedit_sf_symbol != '' then Settings.shift_config.preedit_sf_symbol else if Settings.fix_sf_symbol then 'paragraphsign' else 'inset.filled.lefthalf.arrow.left.rectangle'
          ),
        // Shift 状态前景
        shiftButtonForegroundStyle: makeShiftForegroundStyle('shift'),
        shiftButtonUppercasedForegroundStyle: makeShiftForegroundStyle('shift.fill'),
        shiftButtonCapsLockedForegroundStyle: makeShiftForegroundStyle('capslock.fill'),
      },
  }
);

local inputModeModule = (
  local optionStyle(index) = 'cn2enButtonHintSymbolsForegroundStyleOf' + std.toString(index);
  local optionState(option, index) = {
    when: { rimeOption: option, value: true },
    foregroundStyle: optionStyle(index),
  };
  local optionLabel(base, option, index) = base {
    foregroundStyle: optionStyle(index + 1),
    states: [optionState(option, index)],
  };

  {
    build(theme, orientation, keyboardLayout, Settings, color, fontSize, center, createButton, baseHintStyles):: {
      cn2enButton: createButton(
        'cn2en',
        if orientation == 'portrait' then
          keyboardLayout['竖屏按键尺寸']['cn2en键size']
        else
          keyboardLayout['横屏按键尺寸']['cn2en键size'],
        {},
        baseHintStyles,
        false
      ) + {
        action: { keyboardType: 'alphabetic' },
        preediting: editing.tipsPreediting(Settings),
      },
      cn2enButtonForegroundStyle: {
        buttonStyleType: 'assetImage',
        assetImageName: 'chineseState',
        normalColor: color[theme]['按键前景颜色'],
        highlightColor: color[theme]['按键前景颜色'],
        fontSize: fontSize['按键前景文字大小'] - 3,
        center: center['功能键前景文字偏移'] { y: 0.5 },
      },
      cn2enButtonHintSymbolsStyleOf0: baseHintStyles.cn2enButtonHintSymbolsStyleOf0 {
        foregroundStyle: optionStyle(0),
        // 后匹配的状态优先，保留原先 s2s、s2t、s2hk、s2tw 的选择顺序。
        states: [
          optionState('s2tw', 3),
          optionState('s2hk', 2),
          optionState('s2t', 1),
          optionState('s2s', 0),
        ],
      },
      cn2enButtonHintSymbolsStyleOf4: optionLabel(baseHintStyles.cn2enButtonHintSymbolsStyleOf4, 'english_chinese', 4),
      cn2enButtonHintSymbolsStyleOf6: optionLabel(baseHintStyles.cn2enButtonHintSymbolsStyleOf6, 'super_tips', 6),
      cn2enButtonHintSymbolsStyleOf8: optionLabel(baseHintStyles.cn2enButtonHintSymbolsStyleOf8, 'abbrev', 8),
      cn2enButtonHintSymbolsStyleOf10: optionLabel(baseHintStyles.cn2enButtonHintSymbolsStyleOf10, 'chaifen_switch', 10),
      cn2enButtonHintSymbolsStyle: baseHintStyles.cn2enButtonHintSymbolsStyle {
        symbolStyles: [
          'cn2enButtonHintSymbolsStyleOf0',
          'cn2enButtonHintSymbolsStyleOf4',
          'cn2enButtonHintSymbolsStyleOf6',
          'cn2enButtonHintSymbolsStyleOf8',
          'cn2enButtonHintSymbolsStyleOf10',
        ],
      },
    },
  }
);

{
  shiftPreeditSwipeActions: shiftPreeditSwipeActions,

  buildShift(theme, orientation, keyboardLayout, Settings, color, fontSize, createButton, baseHintStyles)::
    shiftModule.build(theme, orientation, keyboardLayout, Settings, color, fontSize, createButton, baseHintStyles),

  build(theme, orientation, keyboardLayout, Settings, color, fontSize, center, createButton, baseHintStyles)::
    inputModeModule.build(theme, orientation, keyboardLayout, Settings, color, fontSize, center, createButton, baseHintStyles),
}
