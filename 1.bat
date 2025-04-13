@echo off
echo 正在创建Godot项目目录结构...

:: 核心系统目录
mkdir config
mkdir systems
mkdir systems\terrain
mkdir systems\country
mkdir systems\ui

:: 资源目录
mkdir resources
mkdir resources\textures
mkdir resources\audio
mkdir resources\fonts

:: 游戏场景目录
mkdir scenes
mkdir scenes\main
mkdir scenes\ui

:: 开发文档目录
mkdir docs
mkdir docs\design
mkdir docs\technical

:: 配置文件占位符
type nul > config\TerrainConfig.tres
type nul > config\WorldConfig.tres
type nul > config\CountyConfig.tres



echo 目录结构创建完成！
echo 项目结构概览：
tree /F