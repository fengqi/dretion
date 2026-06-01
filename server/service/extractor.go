package service

import (
	"fmt"
	"strings"

	"github.com/PuerkitoBio/goquery"
	"github.com/oliveagle/jsonpath"
)

func ExtractJSONPath(data interface{}, expression string) (string, error) {
	if !strings.HasPrefix(expression, "$") {
		expression = "$" + expression
	}
	v, err := jsonpath.JsonPathLookup(data, expression)
	if err != nil {
		return "", fmt.Errorf("JSONPath 提取失败: %w", err)
	}
	if v == nil {
		return "", fmt.Errorf("JSONPath 提取结果为空: %s", expression)
	}
	return fmt.Sprintf("%v", v), nil
}

func ExtractCSSSelector(html string, selector string) (string, error) {
	doc, err := goquery.NewDocumentFromReader(strings.NewReader(html))
	if err != nil {
		return "", fmt.Errorf("HTML 解析失败: %w", err)
	}

	el := doc.Find(selector).First()
	if el.Length() == 0 {
		return "", fmt.Errorf("CSS 选择器未匹配到元素: %s", selector)
	}

	return strings.TrimSpace(el.Text()), nil
}
