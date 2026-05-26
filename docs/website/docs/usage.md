---
sidebar_position: 4
---

# 使用指南

## 添加软件

1. 浏览器打开 `http://your-server:8080`
2. 点击右下角管理后台按钮，输入管理员密码登录
3. 点击「新增」按钮
4. 填写软件信息

### 检测方式

#### GitHub Release

适用于托管在 GitHub 的开源软件：

- 在官网输入 `https://github.com/owner/repo` 时自动识别
- 仓库格式：`owner/repo`（如 `nginx/nginx`）
- 提取表达式：可选，默认 `.tag_name`

#### HTTP API

适用于提供版本查询接口的软件：

- 填入 API URL
- 提取表达式使用 JSONPath 语法，例如：
  - `.tag_name` — 提取顶层字段
  - `.data.version` — 提取嵌套字段
  - `.assets[0].name` — 提取数组元素

#### HTML 抓取

适用于在页面直接展示版本号的软件：

- 填入页面 URL
- CSS Selector 语法，例如：
  - `#version` — ID 选择器
  - `.release-version` — 类选择器
  - `table td:first-child a` — 表格首列链接

##### CSS 选择器注意事项

dretion 使用的 `csslib` 库（v1.0.2）支持的 CSS 选择器有限，以下为实测可用的语法：

| 语法 | 示例 | 说明 |
|------|------|------|
| 标签选择器 | `td` | 按元素名匹配 |
| 类选择器 | `.version` | 按 class 匹配 |
| ID 选择器 | `#app` | 按 id 匹配 |
| 后代组合器 | `table td` | 空格分隔，匹配任意后代 |
| 子组合器 | `section > table` | `>` 匹配直接子元素 |
| 相邻兄弟组合器 | `td:first-child + td` | `+` 匹配紧随的目标元素 |
| 通用兄弟组合器 | `td:first-child ~ td` | `~` 匹配之后的所有兄弟元素 |
| `:first-child` | `tr:first-child` | 父元素下的第一个子元素（仅算元素节点，忽略空白文本） |
| `:last-child` | `tr:last-child` | 父元素下的最后一个子元素 |
| `:only-child` | `td:only-child` | 父元素下唯一的子元素 |
| `:nth-child(n)` | `td:nth-child(2)` | ⚠️ 按 DOM 节点索引（含空白文本节点），实际使用时可能需要调整 n 值 |

**不支持的选择器：**
- `:nth-of-type()` — 抛出 `UnimplementedError`
- `:first-of-type` / `:last-of-type` — 同样未实现

**HTML 空白文本节点的影响：**

`package:html` 解析 HTML 时，换行和缩进会生成为文本节点。当使用 `:nth-child()` 时需注意实际索引：

```html
<tbody>
  <tr>                               <!-- tbody 的第 2 个子节点（索引 1） -->
    <td>版本</td>                    <!-- tr 的第 2 个子节点（索引 1） -->
    <td>2.7.6</td>                   <!-- tr 的第 4 个子节点（索引 3） -->
    <td class="text-center"></td>    <!-- tr 的第 6 个子节点（索引 5） -->
  </tr>
</tbody>
```

故 `td:nth-child(2)` 匹配的是 "版本" 而非 "2.7.6"。

**推荐方案：用 `:first-child` + `+` 绕过文本节点**

`+` 相邻兄弟组合器使用 `previousElementSibling`（仅算元素节点），不受空白文本节点影响：

```
tr:first-child td:first-child + td
```

该选择器取每个 table 第一行第一列的 `<td>` 的下一个 `<td>` 元素。配合 `.first` 匹配第一个 table 就是版本号。

**调试技巧：**

1. 浏览器 F12 → Elements 面板 → 右键目标元素 → **Copy → Copy selector** 可快速获得参考选择器
2. 将获得的 `:nth-child()` 选择器按上述规则改写为 `:first-child` + `+` 的形式
3. 也可使用 [SelectorGadget](https://selectorgadget.com) 在线点选生成

### 当前部署版本

- **手动填写** — 当前在用的版本号
- **自动检测** — 使用与最新版本相同的检测方式

## 公开列表

首页展示所有软件的版本状态卡片：

| 状态 | 颜色 | 说明 |
|---|---|---|
| 已是最新 | 🟢 绿 | 当前版本已是最新 |
| 有新版本 | 🔴 红 | 最新发布版本 > 当前版本 |
| 待确认 | 🟡 黄 | 当前版本未设置 |

支持按「全部 / 有更新 / 待确认」过滤。

## 版本检测

- **手动检测** — 在管理后台点击单条检测或全部检测
- **定时检测** — 按设定的间隔自动全量检测

检测到新版本时会：
1. 更新数据库中的 `latest_version`
2. 写入版本变更历史
3. 推送已勾选的通知渠道
