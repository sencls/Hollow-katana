# Hollow Katana 项目技术教学指南

> 📚 项目类型：2D 动作游戏引擎
> 💻 开发语言：C++17
> 🎨 图形库：EasyX
> 🛠️ 构建工具：Visual Studio 2022

---

## 📖 目录

1. [项目概述](#项目概述)
2. [技术栈详解](#技术栈详解)
3. [架构设计分析](#架构设计分析)
4. [设计模式深度解析](#设计模式深度解析)
5. [核心模块详解](#核心模块详解)
6. [代码文件功能说明](#代码文件功能说明)
7. [学习路径建议](#学习路径建议)

---

## 项目概述

**Hollow Katana** 是一个精致的 2D 动作游戏引擎，灵感来源于《空洞骑士》的动作风格。项目采用现代 C++17 标准，使用 EasyX 图形库进行渲染，实现了完整的角色控制、战斗系统、AI 敌人、状态机架构等游戏开发核心功能。

### 核心特性

- 🎮 **完整的角色控制系统**：移动、跳跃、翻滚、攻击
- ⚔️ **丰富的战斗系统**：多种攻击方式（飞镖、丝绸、剑）
- 🤖 **智能敌人 AI**：基于状态机的敌人行为系统
- ⏱️ **子弹时间系统**：时间缩放效果
- 🎨 **动画系统**：帧动画、图集支持
- 🔲 **碰撞检测系统**：精确的物理碰撞处理

### 项目结构

```
Hollow katana/
├── Hollow katana.sln          # Visual Studio 解决方案
├── resources/                  # 资源目录
│   ├── audio/                 # 音频资源
│   ├── enemy/                 # 敌人素材
│   ├── player/                # 玩家素材
│   ├── background.png         # 背景图
│   └── ui_heart.png           # UI 心形图标
└── 源代码文件（.h/.cpp）      # 21个头文件 + 14个实现文件
```

---

## 技术栈详解

### 编程语言：C++17

本项目使用 C++17 标准，充分利用现代 C++ 特性：

**使用的 C++17 特性：**
- `std::optional` - 可选类型，用于可能为空的返回值
- `std::variant` - 类型安全的联合体
- 结构化绑定 - 用于遍历容器
- `if constexpr` - 编译期条件判断
- `inline` 变量 - 简化单例模式实现
- 折叠表达式 - 简化变参模板

**代码示例（Timer 类中的 optional 使用）：**
```cpp
// timer.h
class Timer
{
private:
    std::optional<float> remaining_time_;  // 可选的剩余时间

public:
    bool is_running() const
    {
        return remaining_time_.has_value();  // 检查是否在运行
    }
};
```

### 图形库：EasyX

EasyX 是 Windows 平台上轻量级的 C++ 图形库，适合 2D 游戏开发入门。

**核心功能使用：**

| 功能 | API | 用途 |
|------|-----|------|
| 窗口创建 | `initgraph(w, h)` | 创建图形窗口 |
| 资源加载 | `loadimage(path)` | 加载图像资源 |
| 透明贴图 | `putimagePNG()` | 绘制透明 PNG |
| 批渲染 | `BeginBatchDraw()` / `EndBatchDraw()` | 优化渲染性能 |
| 输入处理 | `GetMessage()` | 获取输入消息 |

**批渲染优化示例（main.cpp）：**
```cpp
BeginBatchDraw();  // 开始批渲染

// 绘制背景
putimagePNG(0, 0, &img_background);

// 绘制所有角色
CharacterManager::instance()->on_render();

EndBatchDraw();    // 提交批渲染
```

### 多媒体库：WINMM.lib & MSIMG32.lib

- **WINMM.lib**：Windows 多媒体 API，用于音频播放
- **MSIMG32.lib**：提供透明混合等高级图像处理功能

---

## 架构设计分析

### 整体架构图

```
┌─────────────────────────────────────────────────────────┐
│                      主循环 (main.cpp)                   │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌─────────┐ │
│  │ 输入处理 │→│ 逻辑更新 │→│ 碰撞检测 │→│ 渲染输出 │ │
│  └──────────┘  └──────────┘  └──────────┘  └─────────┘ │
└─────────────────────────────────────────────────────────┘
         │              │              │              │
         ▼              ▼              ▼              ▼
    ┌─────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐
    │ ExMessage│  │BulletTime│  │Collision │  │ Character│
    │  输入消息 │  │ Manager  │  │ Manager  │  │ Manager  │
    └─────────┘   └──────────┘   └──────────┘   └──────────┘
                                      │              │
                                      ▼              ▼
                                ┌──────────┐   ┌──────────┐
                                │Collision │   │ Character│
                                │   Box    │   │ Player   │
                                └──────────┘   │ Enemy    │
                                               │ Barb     │
                                               │ Sword    │
                                               └──────────┘
```

### 主循环架构

游戏采用经典的**游戏循环（Game Loop）**架构：

```cpp
// main.cpp - 主循环伪代码
while (!is_quit)
{
    // 1. 计算时间增量
    delta = current_time - last_time;

    // 2. 处理输入
    CharacterManager::instance()->on_input(msg);

    // 3. 更新逻辑（带子弹时间缩放）
    float scaled_delta = BulletTimeManager::instance()->on_update(delta);
    CharacterManager::instance()->on_update(scaled_delta);

    // 4. 碰撞检测
    CollisionManager::instance()->process_collide();

    // 5. 渲染输出
    BeginBatchDraw();
    CharacterManager::instance()->on_render();
    EndBatchDraw();
}
```

**主循环设计原则：**
- **固定时间步长**：目标 144 FPS，每帧约 6.94ms
- **输入-更新-渲染分离**：保证逻辑与渲染解耦
- **时间缩放支持**：子弹时间通过缩放 delta 实现
- **批渲染优化**：减少绘制调用次数

---

## 设计模式深度解析

### 1. 单例模式 (Singleton Pattern)

**定义**：确保一个类只有一个实例，并提供全局访问点。

**应用场景**：全局管理器类

**实现代码（resources_manager.h）：**
```cpp
class ResourcesManager
{
private:
    static ResourcesManager* manager_;  // 静态实例指针
    ResourcesManager() = default;       // 私有构造函数

public:
    static ResourcesManager* instance()
    {
        if (manager_ == nullptr)        // 懒汉式初始化
        {
            manager_ = new ResourcesManager();
        }
        return manager_;
    }

    // 禁止拷贝和移动
    ResourcesManager(const ResourcesManager&) = delete;
    ResourcesManager& operator=(const ResourcesManager&) = delete;
};

// 初始化静态成员
ResourcesManager* ResourcesManager::manager_ = nullptr;
```

**项目中的单例类：**
| 类名 | 职责 |
|------|------|
| `ResourcesManager` | 资源加载与管理 |
| `CharacterManager` | 角色生命周期管理 |
| `CollisionManager` | 碰撞盒注册与检测 |
| `BulletTimeManager` | 时间缩放控制 |

**优缺点分析：**
- ✅ 优点：全局唯一、访问方便
- ⚠️ 缺点：难以测试、可能造成隐式依赖

---

### 2. 状态模式 (State Pattern)

**定义**：允许对象在内部状态改变时改变其行为。

**应用场景**：角色行为状态管理

**状态机架构（state_machine.h）：**
```cpp
class StateNode
{
public:
    virtual void on_enter() {}      // 进入状态时调用
    virtual void on_update(float delta) {}  // 每帧更新
    virtual void on_exit() {}       // 退出状态时调用
};

class StateMachine
{
private:
    StateNode* current_state_;      // 当前状态

public:
    void change_state(StateNode* new_state)
    {
        if (current_state_)
        {
            current_state_->on_exit();  // 退出当前状态
        }
        current_state_ = new_state;
        current_state_->on_enter();    // 进入新状态
    }

    void on_update(float delta)
    {
        if (current_state_)
        {
            current_state_->on_update(delta);
        }
    }
};
```

**玩家状态示例（player_state_nodes.h）：**
```cpp
// 空闲状态
class PlayerStateIdle : public StateNode
{
private:
    Player* player_;

public:
    PlayerStateIdle(Player* player) : player_(player) {}

    void on_enter() override
    {
        player_->set_animation("idle");
    }

    void on_update(float delta) override
    {
        // 如果有移动输入，切换到跑步状态
        if (player_->get_move_axis() != 0)
        {
            player_->get_state_machine()->change_state(
                player_->get_state_run()
            );
        }
    }
};

// 攻击状态
class PlayerStateAttack : public StateNode
{
private:
    Player* player_;
    float attack_timer_;
    bool has_triggered_damage_;

public:
    void on_update(float delta) override
    {
        attack_timer_ += delta;

        // 攻击动画中段触发伤害
        if (!has_triggered_damage_ && attack_timer_ >= 0.1f)
        {
            player_->trigger_attack_damage();
            has_triggered_damage_ = true;
        }

        // 攻击动画结束，返回空闲
        if (attack_timer_ >= player_->get_attack_duration())
        {
            player_->get_state_machine()->change_state(
                player_->get_state_idle()
            );
        }
    }
};
```

**状态转换图（玩家）：**
```
        [按攻击键]
    Idle ─────────→ Attack
     ↑                │
     │                │ [动画结束]
     │                ↓
     ←───────────────┘
 [无输入/落地]

    [按翻滚]         [跳跃键]
    Idle ─────→ Roll    Jump
                 ↑       │
                 │       │ [落地]
                 │       ↓
                 └──── Fall
```

**状态模式优势：**
- ✅ 状态逻辑独立，易于维护
- ✅ 状态转换清晰
- ✅ 新增状态不影响现有代码

---

### 3. 工厂模式 (Factory Pattern)

**定义**：定义创建对象的接口，让子类决定实例化哪个类。

**应用场景**：碰撞盒创建

**实现代码（collision_manager.h）：**
```cpp
class CollisionManager
{
public:
    // 工厂方法：创建并注册碰撞盒
    CollisionBox* create_collision_box(
        CollisionType type,      // 碰撞类型
        Character* owner,        // 所属角色
        const Vector2& offset,   // 偏移位置
        const Vector2& size      // 尺寸大小
    )
    {
        CollisionBox* box = new CollisionBox(type, owner, offset, size);
        collision_boxes_.push_back(box);  // 注册到管理器
        return box;
    }
};
```

**使用示例（character.cpp）：**
```cpp
// Character 构造函数中创建碰撞盒
Character::Character()
{
    // 通过工厂方法创建碰撞盒
    hit_box_ = CollisionManager::instance()->create_collision_box(
        CollisionType::Hit,      // 类型
        this,                    // 所属者
        {10, 10},                // 偏移
        {40, 60}                 // 尺寸
    );

    hurt_box_ = CollisionManager::instance()->create_collision_box(
        CollisionType::Hurt,
        this,
        {5, 5},
        {50, 70}
    );
}
```

---

### 4. 观察者模式 (Observer Pattern)

**定义**：定义对象间的一对多依赖，当状态变化时通知所有依赖者。

**应用场景**：碰撞事件通知、计时器回调

**碰撞回调实现：**
```cpp
// collision_manager.h
// 定义碰撞回调函数类型
using CollisionCallback = std::function<void(Character*, Character*)>;

class CollisionBox
{
private:
    CollisionCallback on_collide_callback_;  // 碰撞回调

public:
    void set_on_collide(CollisionCallback callback)
    {
        on_collide_callback_ = callback;
    }

    void trigger_collide(Character* other)
    {
        if (on_collide_callback_)
        {
            on_collide_callback_(owner_, other);  // 调用回调
        }
    }
};

// 使用示例（player.cpp）
Player::Player()
{
    hurt_box_->set_on_collide([this](Character* owner, Character* other)
    {
        this->take_damage(1);  // 受到伤害时调用
    });
}
```

**计时器回调（timer.h）：**
```cpp
class Timer
{
private:
    std::function<void()> timeout_callback_;  // 超时回调

public:
    void set_timeout(std::function<void()> callback)
    {
        timeout_callback_ = callback;
    }

    void on_update(float delta)
    {
        if (*remaining_time_ <= 0)
        {
            if (timeout_callback_)
            {
                timeout_callback_();  // 触发回调
            }
        }
    }
};
```

---

## 核心模块详解

### 模块 1：角色系统 (Character System)

**核心类：**`Character` (character.h/cpp)

**职责：**所有游戏角色的基类，提供统一的角色属性和行为接口

**核心属性：**
```cpp
class Character
{
protected:
    // 基础属性
    Vector2 position_;           // 位置坐标
    Vector2 velocity_;           // 速度向量
    int hp_;                     // 生命值
    int max_hp_;                 // 最大生命值

    // 物理属性
    float gravity_;              // 重力加速度
    float move_speed_;           // 移动速度
    float jump_force_;           // 跳跃力度

    // 状态属性
    bool is_grounded_;           // 是否在地面
    bool is_facing_right_;       // 朝向
    float invincible_timer_;     // 无敌时间

    // 组件
    StateMachine* state_machine_;   // 状态机
    Animation* current_animation_;  // 当前动画
    CollisionBox* hit_box_;         // 攻击碰撞盒
    CollisionBox* hurt_box_;        // 受击碰撞盒

public:
    // 核心接口
    virtual void on_update(float delta);
    virtual void on_render();
    virtual void take_damage(int damage);
    virtual void on_die();
};
```

**物理更新逻辑：**
```cpp
void Character::on_update(float delta)
{
    // 1. 应用重力
    velocity_.y += gravity_ * delta;

    // 2. 更新位置
    position_ += velocity_ * delta;

    // 3. 地面检测
    if (position_.y >= ground_level_)
    {
        position_.y = ground_level_;
        velocity_.y = 0;
        is_grounded_ = true;
    }
    else
    {
        is_grounded_ = false;
    }

    // 4. 更新无敌时间
    if (invincible_timer_ > 0)
    {
        invincible_timer_ -= delta;
    }

    // 5. 更新状态机
    state_machine_->on_update(delta);

    // 6. 更新碰撞盒位置
    hit_box_->update_position(position_);
    hurt_box_->update_position(position_);

    // 7. 更新动画
    current_animation_->on_update(delta);
}
```

---

### 模块 2：动画系统 (Animation System)

**核心类：**`Animation`, `Atlas` (animation.h, atlas.h)

**职责：**管理帧动画播放和图集资源

**图集系统（atlas.h）：**
```cpp
class Atlas
{
private:
    std::vector<IMAGE> frames_;     // 所有帧图像
    int frame_width_;               // 帧宽度
    int frame_height_;              // 帧高度

public:
    // 从文件序列加载图集
    void load(const std::string& path, int frame_count,
              int width, int height)
    {
        for (int i = 0; i < frame_count; i++)
        {
            std::string frame_path =
                path + "_" + std::to_string(i) + ".png";

            IMAGE img;
            loadimage(&img, frame_path.c_str());
            frames_.push_back(img);
        }

        frame_width_ = width;
        frame_height_ = height;
    }

    const IMAGE& get_frame(int index) const
    {
        return frames_[index];
    }
};
```

**动画播放器（animation.h）：**
```cpp
class Animation
{
private:
    Atlas* atlas_;              // 图集资源
    int current_frame_;         // 当前帧索引
    float frame_timer_;         // 帧计时器
    float frame_interval_;      // 帧间隔（秒）
    bool is_looping_;           // 是否循环
    AnchorMode anchor_mode_;    // 锚点模式

public:
    Animation(Atlas* atlas, float fps, bool looping,
              AnchorMode anchor = AnchorMode::Center)
        : atlas_(atlas)
        , current_frame_(0)
        , frame_timer_(0)
        , frame_interval_(1.0f / fps)
        , is_looping_(looping)
        , anchor_mode_(anchor)
    {}

    void on_update(float delta)
    {
        frame_timer_ += delta;

        // 帧切换逻辑
        if (frame_timer_ >= frame_interval_)
        {
            frame_timer_ -= frame_interval_;
            current_frame_++;

            // 循环或结束
            if (current_frame_ >= atlas_->get_frame_count())
            {
                if (is_looping_)
                {
                    current_frame_ = 0;  // 循环播放
                }
                else
                {
                    current_frame_ =      // 停在最后一帧
                        atlas_->get_frame_count() - 1;
                }
            }
        }
    }

    void render(const Vector2& position)
    {
        const IMAGE& frame = atlas_->get_frame(current_frame_);

        int x = position_.x;
        int y = position_.y;

        // 根据锚点模式调整位置
        switch (anchor_mode_)
        {
            case AnchorMode::Center:
                x -= frame_width_ / 2;
                y -= frame_height_ / 2;
                break;
            case AnchorMode::Bottom:
                x -= frame_width_ / 2;
                y -= frame_height_;
                break;
        }

        putimagePNG(x, y, &frame);
    }
};
```

**锚点模式说明：**
```cpp
enum class AnchorMode
{
    TopLeft,     // 左上角为锚点
    Center,      // 中心为锚点（适用于角色）
    Bottom,      // 底部中心为锚点（适用于地面角色）
};
```

---

### 模块 3：碰撞系统 (Collision System)

**核心类：**`CollisionManager`, `CollisionBox` (collision_manager.h/cpp, collision_box.h)

**职责：**管理碰撞盒注册和碰撞检测

**碰撞盒类型：**
```cpp
enum class CollisionType
{
    Hit,      // 攻击盒（造成伤害）
    Hurt,     // 受击盒（接收伤害）
    Sensor    // 传感器（仅检测，不造成伤害）
};
```

**AABB 碰撞检测算法：**
```cpp
bool CollisionManager::check_collision(
    const CollisionBox* box1,
    const CollisionBox* box2)
{
    // AABB (Axis-Aligned Bounding Box) 碰撞检测
    return !(box1->get_left() > box2->get_right() ||
             box1->get_right() < box2->get_left() ||
             box1->get_top() > box2->get_bottom() ||
             box1->get_bottom() < box2->get_top());
}
```

**碰撞处理流程：**
```cpp
void CollisionManager::process_collide()
{
    // 遍历所有碰撞盒对
    for (size_t i = 0; i < collision_boxes_.size(); i++)
    {
        for (size_t j = i + 1; j < collision_boxes_.size(); j++)
        {
            CollisionBox* box1 = collision_boxes_[i];
            CollisionBox* box2 = collision_boxes_[j];

            // 跳过同属一个角色的碰撞盒
            if (box1->get_owner() == box2->get_owner())
                continue;

            // 检测 Hit-Hurt 碰撞
            if ((box1->get_type() == CollisionType::Hit &&
                 box2->get_type() == CollisionType::Hurt) ||
                (box1->get_type() == CollisionType::Hurt &&
                 box2->get_type() == CollisionType::Hit))
            {
                if (check_collision(box1, box2))
                {
                    // 触发碰撞回调
                    box1->trigger_collide(box2->get_owner());
                    box2->trigger_collide(box1->get_owner());
                }
            }
        }
    }
}
```

**碰撞盒位置更新：**
```cpp
void CollisionBox::update_position(const Vector2& character_position)
{
    // 碰撞盒位置 = 角色位置 + 偏移
    position_.x = character_position.x + offset_.x;
    position_.y = character_position.y + offset_.y;
}
```

---

### 模块 4：战斗系统 (Combat System)

**核心类：**`Barb`, `Sword` (barb.h/cpp, sword.h/cpp)

**职责：**实现各种攻击方式和弹道

#### 飞镖（Barb）

**攻击阶段：**
```cpp
enum class BarbPhase
{
    Aiming,     // 瞄准阶段（停留）
    Dashing,    // 冲刺阶段
    Breaking    // 破碎阶段
};
```

**飞镖行为逻辑：**
```cpp
void Barb::on_update(float delta)
{
    switch (phase_)
    {
        case BarbPhase::Aiming:
        {
            // 瞄准阶段：停留在空中
            aiming_timer_ += delta;

            // 瞄准一段时间后进入冲刺
            if (aiming_timer_ >= aiming_duration_)
            {
                phase_ = BarbPhase::Dashing;

                // 计算朝向玩家的速度向量
                Vector2 direction =
                    (player_->get_position() - position_).normalized();
                velocity_ = direction * dash_speed_;
            }
            break;
        }

        case BarbPhase::Dashing:
        {
            // 冲刺阶段：快速移动
            position_ += velocity_ * delta;

            // 冲刺一段时间或击中玩家后破碎
            dash_timer_ += delta;
            if (dash_timer_ >= dash_duration_)
            {
                phase_ = BarbPhase::Breaking;
            }
            break;
        }

        case BarbPhase::Breaking:
        {
            // 破碎阶段：播放破碎动画后销毁
            break_animation_timer_ += delta;
            if (break_animation_timer_ >= break_animation_duration_)
            {
                CharacterManager::instance()->remove_character(this);
            }
            break;
        }
    }
}
```

#### 剑（Sword）

**直线飞行攻击：**
```cpp
void Sword::on_update(float delta)
{
    // 简单的直线飞行
    position_ += velocity_ * delta;

    // 飞出屏幕范围后销毁
    if (position_.x < -100 || position_.x > 1380 ||
        position_.y < -100 || position_.y > 820)
    {
        CharacterManager::instance()->remove_character(this);
    }
}
```

---

### 模块 5：子弹时间系统 (Bullet Time System)

**核心类：**`BulletTimeManager` (bullet_time_manager.h/cpp)

**职责：**控制游戏时间流速，实现慢动作效果

**实现原理：**
```cpp
class BulletTimeManager
{
private:
    float time_scale_;        // 时间缩放比例（1.0 = 正常，0.5 = 半速）
    float bullet_time Gauge_  // 子弹时间能量槽

public:
    float on_update(float delta)
    {
        // 应用时间缩放
        float scaled_delta = delta * time_scale_;

        // 消耗子弹时间能量
        if (time_scale_ < 1.0f)
        {
            bullet_time_gauge_ -= delta * 20;  // 消耗速率

            // 能量耗尽，恢复正常时间
            if (bullet_time_gauge_ <= 0)
            {
                time_scale_ = 1.0f;
            }
        }

        return scaled_delta;
    }

    void activate_bullet_time()
    {
        if (bullet_time_gauge_ > 0)
        {
            time_scale_ = 0.2f;  // 时间变为 20% 速度
        }
    }

    void deactivate_bullet_time()
    {
        time_scale_ = 1.0f;  // 恢复正常速度
    }
};
```

**使用效果：**
```cpp
// main.cpp 中的使用
float delta = calculate_delta_time();
float scaled_delta = BulletTimeManager::instance()->on_update(delta);

// 所有游戏逻辑使用 scaled_delta 而不是 delta
CharacterManager::instance()->on_update(scaled_delta);
```

---

## 代码文件功能说明

### 核心系统文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `main.cpp` | ~150 | 游戏入口，主循环，初始化与清理 |
| `character.h` | ~80 | 角色基类定义 |
| `character.cpp` | ~200 | 角色基础逻辑实现（移动、物理、受伤） |
| `character_manager.h/cpp` | ~100 | 角色管理器，单例模式管理所有角色 |

### 状态系统文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `state_machine.h` | ~50 | 状态机类定义 |
| `state_node.h` | ~30 | 状态节点基类 |
| `player_state_nodes.h` | ~200 | 玩家所有状态类定义 |
| `enemy_state_nodes.h` | ~250 | 敌人所有状态类定义 |

### 角色文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `player.h` | ~60 | 玩家类定义 |
| `player.cpp` | ~150 | 玩家具体实现（输入处理、攻击） |
| `enemy.h` | ~80 | 敌人类定义 |
| `enemy.cpp` | ~180 | 敌人AI实现（行为逻辑、攻击方式） |

### 战斗系统文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `barb.h` | ~40 | 飞镖类定义 |
| `barb.cpp` | ~120 | 飞镖三阶段攻击实现 |
| `sword.h` | ~30 | 剑类定义 |
| `sword.cpp` | ~50 | 剑的飞行逻辑实现 |

### 资源与动画文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `resources_manager.h/cpp` | ~100 | 资源管理器，单例模式 |
| `animation.h` | ~60 | 动画播放器类 |
| `atlas.h` | ~50 | 图集类，管理序列帧 |

### 物理系统文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `collision_manager.h/cpp` | ~150 | 碰撞检测管理器 |
| `collision_box.h` | ~60 | 碰撞盒类 |
| `vector2.h` | ~120 | 2D 向量数学库 |

### 工具类文件

| 文件 | 行数估算 | 功能描述 |
|------|---------|---------|
| `timer.h` | ~40 | 计时器类，支持单次和循环 |
| `bullet_time_manager.h/cpp` | ~80 | 子弹时间管理器 |

---

## 学习路径建议

### 入门阶段（1-2周）

1. **熟悉 C++ 基础**
   - 类与对象
   - 继承与多态
   - 智能指针
   - 标准库容器

2. **理解游戏循环**
   - 阅读 `main.cpp`
   - 理解输入-更新-渲染循环
   - 理解时间增量（Delta Time）的作用

3. **学习向量数学**
   - 阅读 `vector2.h`
   - 理解向量加减乘除
   - 理解向量归一化

### 进阶阶段（2-4周）

1. **掌握设计模式**
   - 单例模式：阅读 `resources_manager.h`
   - 状态模式：阅读 `state_machine.h` 和 `player_state_nodes.h`
   - 观察者模式：阅读 `collision_manager.h`

2. **理解动画系统**
   - 阅读 `animation.h` 和 `atlas.h`
   - 理解帧动画原理
   - 理解图集加载

3. **学习碰撞检测**
   - 阅读 `collision_manager.h` 和 `collision_box.h`
   - 理解 AABB 算法
   - 理解碰撞回调机制

### 高级阶段（4-8周）

1. **深入角色系统**
   - 阅读 `character.h/cpp`
   - 理解重力系统
   - 理解状态机整合

2. **研究敌人 AI**
   - 阅读 `enemy.h/cpp` 和 `enemy_state_nodes.h`
   - 理解敌人行为逻辑
   - 理解不同攻击方式的实现

3. **学习战斗系统**
   - 阅读 `barb.h/cpp` 和 `sword.h/cpp`
   - 理解弹道设计
   - 理解伤害判定

### 实践项目建议

1. **为玩家添加新能力**
   - 添加二段跳
   - 添加冲刺技能
   - 添加蓄力攻击

2. **扩展敌人类型**
   - 添加近战敌人
   - 添加飞行敌人
   - 添加 BOSS 战

3. **优化系统性能**
   - 优化碰撞检测
   - 添加对象池
   - 优化渲染批处理

---

## 附录：关键概念速查表

### 游戏循环
```
while (running) {
    process_input();
    update_logic(delta);
    detect_collision();
    render_frame();
}
```

### 状态转换
```
current_state->on_exit();
new_state->on_enter();
current_state = new_state;
```

### AABB 碰撞检测
```
!(box1.left > box2.right ||
  box1.right < box2.left ||
  box1.top > box2.bottom ||
  box1.bottom < box2.top)
```

### 向量归一化
```
length = sqrt(x*x + y*y)
normalized.x = x / length
normalized.y = y / length
```

---

## 总结

**Hollow Katana** 项目展示了一个完整 2D 游戏引擎的核心架构：

✨ **架构亮点：**
- 清晰的模块划分
- 完善的设计模式应用
- 可扩展的状态系统
- 高效的碰撞检测

🎯 **核心价值：**
- 游戏开发基础教学
- 设计模式实战案例
- C++ 面向对象设计实践
- 游戏引擎架构参考

希望这份教学指南能帮助你深入理解游戏开发的精髓！(｀･ω･´)b

---

*文档版本：1.0*
*最后更新：2026-03-18*
*制作：蕾姆*
