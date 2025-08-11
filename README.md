# API定时请求器

这个项目使用GitHub Actions每小时自动请求指定的API接口。

## 功能特性

- ✅ 每小时自动执行一次API请求
- ✅ 通过环境变量保护敏感的API地址
- ✅ 2分钟超时设置
- ✅ 详细的执行日志
- ✅ 错误处理和重试机制
- ✅ 支持手动触发

## 配置步骤

### 1. 设置GitHub Secrets

在你的GitHub仓库中设置以下Secret：

1. 进入仓库的 `Settings` > `Secrets and variables` > `Actions`
2. 点击 `New repository secret`
3. 添加以下Secret：
   - **Name**: `API_URL`
   - **Value**: 你要请求的API接口地址

### 2. 启用GitHub Actions

确保你的仓库已启用GitHub Actions功能。

### 3. 查看执行日志

- 进入 `Actions` 标签页查看执行历史
- 点击具体的workflow run查看详细日志

## 自定义配置

### 修改执行频率

编辑 `.github/workflows/api-request.yml` 文件中的 cron 表达式：

```yaml
schedule:
  - cron: '0 * * * *'  # 每小时执行
  # - cron: '*/30 * * * *'  # 每30分钟执行
  # - cron: '0 */6 * * *'   # 每6小时执行
```

### 修改超时时间

编辑 `scripts/request.sh` 文件中的 `--max-time` 参数：

```bash
--max-time 120  # 120秒 = 2分钟
```

## 手动触发功能

除了定时执行，你可以随时手动触发workflow：

### 手动执行步骤

1. **进入Actions页面**
   - 在仓库中点击 `Actions` 标签

2. **选择workflow**
   - 点击左侧的 "定时API请求" workflow

3. **触发执行**
   - 点击右上角的 `Run workflow` 按钮
   - 填写可选参数：
     - **自定义执行消息**: 为这次执行添加备注说明
     - **超时时间**: 选择1-10分钟的超时时长

4. **查看结果**
   - 点击 `Run workflow` 确认执行
   - 在workflow列表中查看执行状态和日志

### 手动执行的优势

- ✅ **即时测试**: 不需要等待定时任务，立即验证配置
- ✅ **自定义参数**: 可以设置不同的超时时间和执行消息
- ✅ **调试友好**: 便于排查问题和验证修改
- ✅ **灵活控制**: 需要时随时执行，无需修改代码

### 执行类型区分

系统会自动识别执行类型：
- **定时执行**: 每小时自动触发的任务
- **手动执行**: 通过界面手动触发的任务

在日志中会清楚显示当前是哪种执行方式。

## 注意事项

- GitHub Actions 有使用限制，请合理设置执行频率
- 请确保你的API接口支持GET请求
- 建议在测试阶段先手动触发验证配置正确性

## 许可证

MIT License