# 游戏初始化检查清单

## 1. 核心系统检查
- [ ] EventSystem初始化
  - 文件路径: `systems/EventSysten.gd`
  - 确保添加到场景树根节点
  ```gdscript
  if get_parent() != get_tree().root:
      get_tree().root.add_child(self)
  ```

## 2. 资源配置检查
- [ ] TerrainConfig
  - 路径: `config/TerrainConfig.tres`
  - 确保WorldManager中正确引用
  ```gdscript
  @export var terrain_config: TerrainConfig = preload("res://config/TerrainConfig.tres")
  ```

- [ ] WorldConfig 
  - 路径: `config/WorldConfig.tres`
  - 确保WorldManager中正确引用

## 3. 初始化顺序验证
1. EventSystem必须最先初始化
2. 然后初始化WorldManager
3. 最后初始化其他系统

## 4. 常见错误排查
```gdscript
# 在WorldManager._ready()中添加调试输出
print("EventSystem实例: ", event_system != null)
print("TerrainConfig加载: ", terrain_config != null) 
print("WorldConfig加载: ", world_config != null)
```

## 5. 测试流程
1. 启动游戏场景
2. 检查控制台输出
3. 验证所有断言通过
4. 测试地形点击功能
