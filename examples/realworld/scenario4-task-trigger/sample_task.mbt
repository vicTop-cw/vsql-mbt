// 场景4 示例任务: 行内压缩 MoonBit 代码(执行器解压后编译执行)
// 任务: 计算 1..10 的平方和并打印(纯 MoonBit, 无依赖)
// 语法约束(场景4实战固化): `fn main {` 无参语法 + `..<` 排除 range

fn main {
  let mut sum : Int = 0
  for i in 1..<11 {
    sum = sum + i * i
  }
  println("sum_of_squares=" + sum.to_string())
  // 期望输出: sum_of_squares=385
}
