## ADDED Requirements

### Requirement: 地球仪地区标记可操作

地图 SHALL 在正射投影可见半球对地区标记做命中检测，选择地区时更新高亮与视角，拖动结束 MUST NOT 当作选择点击。

#### Scenario: 点选近侧地区

- **WHEN** 用户点击地图近半球的地区标记
- **THEN** 地区进入选中状态并更新视角；远半球标记不可点选
