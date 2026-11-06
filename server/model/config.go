package model

type AuthConfig struct {
	Type     string `json:"type"`
	Username string `json:"username,omitempty"`
	Password string `json:"password,omitempty"`
	Token    string `json:"token,omitempty"`
	Key      string `json:"key,omitempty"`
	Value    string `json:"value,omitempty"`
}

type CheckConfig struct {
	// GitHub
	Repo string `json:"repo"`

	// HTTP (api / html_scrape)
	URL    string      `json:"url"`
	Method string      `json:"method"`
	Body   string      `json:"body"`
	Auth   *AuthConfig `json:"auth"`

	// 从响应头提取版本（仅 api 类型；设置后跳过 body 的 JSONPath 提取）
	Header string `json:"header"`

	// 结构化提取
	Expression string `json:"expression"`
	Selector   string `json:"selector"`

	// 后处理（regex/pipe）
	ExtractMode  string `json:"extract_mode"`
	ExtractRegex string `json:"extract_regex"`
	ExtractPipe  string `json:"extract_pipe"`
}
