# AI 辅助 Solidity 合约作业：DailyCheckIn

## 0. 合约方向

我选择“打卡合约”。这个功能可以作为任务系统、社区活动或排行榜的基础：每个钱包每天只能打卡一次，合约记录累计打卡次数，并通过事件公开每次成功打卡的结果。

---

## 1. 我使用的 Prompt

```text
你是一名 Solidity 助手。请为 EVM 兼容链生成一个最小的每日打卡合约，使用 Solidity ^0.8.24，并满足以下要求：

1. 每个钱包地址每个 UTC 自然日只能打卡一次；
2. 保存每个地址的累计打卡次数；
3. 保存最近一次打卡时间或日期；
4. 提供 canCheckIn(address) 只读函数；
5. 成功打卡时触发事件；
6. 不接收或转移代币，不使用 owner、代理升级或外部依赖；
7. 代码尽量短，变量和函数名称容易理解，并添加必要注释；
8. 生成代码后，解释状态变量、函数、事件和权限模型。
```

---

## 2. AI 生成的主要输出（初稿）

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract DailyCheckIn {
    mapping(address => uint256) public checkInCount;
    mapping(address => uint256) public lastCheckInTime;

    event CheckedIn(address indexed user, uint256 timestamp, uint256 totalCount);

    function checkIn() external {
        require(
            block.timestamp >= lastCheckInTime[msg.sender] + 1 days,
            "Already checked in"
        );

        lastCheckInTime[msg.sender] = block.timestamp;
        checkInCount[msg.sender] += 1;

        emit CheckedIn(msg.sender, block.timestamp, checkInCount[msg.sender]);
    }

    function canCheckIn(address user) external view returns (bool) {
        return block.timestamp >= lastCheckInTime[user] + 1 days;
    }
}
```

### AI 对初稿结构的解释

- `checkInCount`：记录每个地址累计成功打卡的次数。
- `lastCheckInTime`：记录每个地址最近一次成功打卡的区块时间戳。
- `checkIn()`：检查距离上次打卡是否已经经过 24 小时；满足条件时更新状态并发出事件。
- `canCheckIn(address)`：只读查询某地址当前是否可以打卡，不会修改链上数据，也不需要支付 gas（由前端本地调用时）。
- `CheckedIn`：让区块浏览器或前端索引器识别成功打卡记录。
- 权限模型：没有管理员；函数使用 `msg.sender`，用户只能为自己的地址打卡。

---

## 3. 人工检查后采用的最终合约源码

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DailyCheckIn
/// @notice Each wallet can check in once per UTC calendar day.
contract DailyCheckIn {
    /// @notice Number of successful check-ins completed by each wallet.
    mapping(address => uint256) public checkInCount;

    /// @notice Last UTC day number on which each wallet checked in.
    /// @dev The day number is block.timestamp divided by 1 day.
    mapping(address => uint256) public lastCheckInDay;

    event CheckedIn(
        address indexed user,
        uint256 indexed day,
        uint256 totalCount
    );

    /// @notice Check in for the current UTC calendar day.
    function checkIn() external {
        uint256 currentDay = block.timestamp / 1 days;

        require(
            lastCheckInDay[msg.sender] != currentDay,
            "Already checked in today"
        );

        lastCheckInDay[msg.sender] = currentDay;
        checkInCount[msg.sender] += 1;

        emit CheckedIn(msg.sender, currentDay, checkInCount[msg.sender]);
    }

    /// @notice Returns whether a wallet can check in during the current UTC day.
    function canCheckIn(address user) external view returns (bool) {
        uint256 currentDay = block.timestamp / 1 days;
        return lastCheckInDay[user] != currentDay;
    }
}
```

---

## 4. 我做过的人工修改或判断

### 修改 1：把“滚动 24 小时”改成“UTC 自然日”

初稿的判断是：

```solidity
block.timestamp >= lastCheckInTime[msg.sender] + 1 days
```

这表示两次打卡之间必须完整经过 24 小时。例如用户周一 23:50 打卡，周二要到 23:50 才能再次打卡，并不符合“每个 UTC 自然日一次”的原始需求。

最终版改为：

```solidity
uint256 currentDay = block.timestamp / 1 days;
lastCheckInDay[msg.sender] != currentDay
```

这样同一个 UTC 日期只能打卡一次，进入下一个 UTC 日期后即可重新打卡。

### 修改 2：修正变量命名

初稿保存的是完整时间戳，所以叫 `lastCheckInTime`。最终版保存的是 UTC 日编号，因此改名为 `lastCheckInDay`，避免变量名称和实际内容不一致。

### 修改 3：调整事件内容

最终事件记录 `user`、`day` 和 `totalCount`。`user` 与 `day` 被设为 `indexed`，方便前端或索引器按用户、日期筛选事件。

### 判断 4：不加入 owner 和管理员功能

这个打卡合约不需要管理员代替用户打卡，也不需要管理员修改计数。删除这类权限可以减少中心化控制和误操作风险。

### 判断 5：不加入代币奖励、转账和外部调用

本次任务重点是理解最小合约。若加入奖励代币，会引入资金权限、余额、重入、奖励滥用等额外问题。因此本版只记录打卡状态，不处理资金。

### 判断 6：保留 `require` 字符串而没有改成 custom error

自定义错误可能更节省部署和回滚数据成本，但 `require(..., "Already checked in today")` 对初学者和区块浏览器更直观。本次选择可读性，而不是过早优化。

---

## 5. 人工检查记录

### 检查点 1：是否能编译

最终版使用 `solc 0.8.24` 编译成功，生成 ABI 和 bytecode，未出现编译错误。

编译器版本：

```text
0.8.24+commit.e11b9ed9.Emscripten.clang
```

### 检查点 2：函数是否符合需求

我按以下行为检查逻辑：

1. 新地址第一次调用 `checkIn()`：应成功，计数从 0 变为 1。
2. 同一地址在同一 UTC 日再次调用：应以 `Already checked in today` 回滚。
3. 进入下一个 UTC 日后再次调用：应成功，计数增加为 2。
4. `canCheckIn(address)` 应与 `checkIn()` 的限制条件保持一致。

### 检查点 3：是否存在明显权限问题

`checkIn()` 没有接收 `user` 参数，而是始终写入 `msg.sender` 对应的数据。因此用户不能直接替其他地址打卡，也不能修改其他地址的次数。合约没有 owner 后门或任意修改积分的函数。

### 检查点 4：是否存在不必要的复杂逻辑

合约没有继承、外部库、代理升级、代币、管理员角色或复杂数组。两个 mapping、一个事件、一个写函数和一个读函数足以完成需求。

### 检查点 5：潜在安全与产品风险

- 合约不转移资产，也不调用外部合约，因此没有明显的重入路径。
- Solidity 0.8.x 默认检查整数上溢和下溢；累计次数理论上溢出时会回滚，但实际不可达到。
- `block.timestamp` 不是精密时钟，区块生产者可能在协议允许范围内对时间戳产生轻微影响。对于无资金价值的每日打卡可以接受，但不应直接用它决定高价值奖励或随机结果。
- 链上数据公开且不可轻易删除，所以不应把姓名、邮箱或其他个人隐私写入打卡事件或状态。
- 公开函数可能被机器人反复尝试调用；同一天的第二次调用会回滚并仍可能消耗 gas。前端应先调用 `canCheckIn`，但合约端的 `require` 仍必须保留，因为前端检查不能代替链上校验。

### 检查点 6：命名是否容易理解

`checkInCount`、`lastCheckInDay`、`checkIn()`、`canCheckIn()` 和 `CheckedIn` 都直接表达用途。注释说明了 `day` 是 `block.timestamp / 1 days` 的结果，而不是普通日期字符串。

---

## 6. 最终判断

AI 初稿可以编译，也没有明显的资金安全问题，但它没有准确实现 Prompt 中的“每个 UTC 自然日一次”，而是实现了“每隔 24 小时一次”。这说明即使代码看起来合理，仍需把每一条需求与实际条件逐项对照。

人工检查后，我保留了初稿的最小结构，修正了时间逻辑、变量命名和事件字段，并决定不加入管理员、代币奖励或外部依赖。最终版本适合作为学习用或测试网 Demo；若未来加入真实奖励，还需要进一步设计反女巫机制、奖励权限、暂停机制和更完整的测试。

---

## 7. Build Log

```text
[1] 选择方向：每日打卡
[2] 编写 Prompt，要求最小实现和 UTC 自然日限制
[3] 阅读 AI 初稿
[4] 发现初稿实现的是滚动 24 小时，而不是 UTC 自然日
[5] 将时间戳比较改为 UTC 日编号比较
[6] 修改变量名和事件字段
[7] 使用 solc 0.8.24 编译最终版
[8] 编译成功，生成 ABI 和 bytecode
[9] 检查权限、外部调用、时间戳风险和隐私问题
```

本提交不包含私钥、助记词、API Key、访问 Token 或 `.env` 文件。
