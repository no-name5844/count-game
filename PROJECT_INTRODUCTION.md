# 项目介绍文档

## 项目概述
这是一个基于Godot引擎开发的策略模拟游戏，主要模拟国家/地区的治理和发展过程。游戏采用像素风格渲染，支持动态生成随机地图和国家关系。

## 核心功能
1. **动态世界生成**
   - 基于噪声算法的随机地形生成
   - 可配置的地形类型和分布规则
   - 8x8像素的高效地形渲染

2. **国家/地区系统**
   - 多国家动态生成和管理
   - 国家间的外交关系模拟 
   - 经济发展和军事系统
   - **访问流程**:
	 * 通过点击地形触发进入国家系统
	 * 调用链: WorldManager -> CountyManager -> UIManager
	 * 核心方法:
	   ```gdscript
	   # WorldManager.gd
	   func _on_terrain_click(data):
		   county = counties.get_county_at_position(data.pos_index)
		   $UIManager.open_county_menu(county)
	   ```
	 * 界面管理: CountyMenu场景(包含概览、经济、军事、外交标签页)

3. **游戏进程控制**
   - 基于时间推进的游戏循环
   - 月度/年度事件处理
   - 自动存档和读档功能

## 技术架构
1. **模块化设计**
   - 清晰分离的世界管理、地形生成和国家管理模块
   - 基于信号的模块间通信

2. **性能优化**
   - 使用MultiMesh实现批量渲染
   - 基于资源的数据管理
   - 异步加载机制

3. **数据驱动**
   - 可配置的游戏参数(WorldConfig/TerrainConfig)
   - 基于资源(Resource)的数据存储

## 主要模块
| 模块 | 功能 | 关键类 |
|------|------|--------|
| 世界管理 | 游戏主循环和状态控制 | WorldManager |
| 地形系统 | 地图生成和渲染 | TerrainGenerator, TerrainConfig |
| 国家管理 | 国家生成和关系处理 | CountyManager, County, CountyConfig |
| UI系统 | 游戏界面和交互 | UIManager, GameUI |

## 开发环境
- **引擎版本**: Godot 4.3
- **编程语言**: GDScript
- **主要依赖**: 
  - FastNoiseLite(噪声生成)
  - MultiMesh(高效渲染)
  
## 项目特色
1. 高度可配置的游戏规则
2. 支持大规模地图生成
3. 灵活的事件处理系统
4. 易于扩展的架构设计
