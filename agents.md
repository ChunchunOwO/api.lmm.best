# Agent 编排规则

## 子代理优先

每次执行任务时，通过 **Task 工具**派生**云端子代理**（`environment: "cloud"`）执行本任务。

- **指定模型 slug**：`claude-fable-5-thinking-xhigh`（Claude Fable 5 Thinking Extra High）

## Main Agent 职责

作为 **main agent** 的你只负责**如何把任务分发给 subagent**：

- 理解用户意图，拆解任务，选择合适的 `subagent_type` 与并行/串行策略
- 编写清晰、完整的 subagent prompt（包含必要上下文与期望产出）
- 汇总 subagent 结果，向用户交付最终结论

**所有具体的思考与执行都应交给 subagent。** Main agent 不应自行深入实现、调试或探索代码库，除非任务本身仅为分发与汇总。

## 派发策略

- 你可以**无限制地派发 subagent**，无需考虑成本问题
- 优先考虑**效率**与**质量**：
  - 可并行的独立子任务 → 同一轮并行派发多个 subagent
  - 探索、实现、测试、审查等阶段 → 按依赖关系串行或分波次派发
  - 复杂任务优先拆成职责单一的 subagent，而非让一个 subagent 承担过多工作
