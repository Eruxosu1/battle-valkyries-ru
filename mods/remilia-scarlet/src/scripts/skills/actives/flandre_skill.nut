// 【已废弃 2026-07-27】
//
// 这个文件原本是芙兰七个技能的公共基类。但 BB 的 inherit 会把父类塞进「以父类名命名的成员」，
// 两级继承（flandre_xxx_skill -> flandre_skill -> skill）会让基类里写的 this.skill 在孙类实例上
// 取不到，getTooltip/isUsable 一调用就抛异常 —— 表现是「技能图标在，鼠标放上去没有任何面板」。
//
// 现在七个技能全部单级继承 scripts/skills/skill，公共逻辑改用 flandre/skill_base.nut 里的
// ::Flandre.* 函数。这个文件保留为空壳只是为了不破坏可能存在的旧引用，不要再往里加东西。
//
// 【2026-07-27 二次修复】此文件曾残留 6039 字节尾部 NUL（未截断写入特征，见冷启动文档 §5.4）。
// 已重写为纯净文本。
