# Moorssmoke - Advanced FiveM Smoking System

A realistic and feature-rich smoking system for FiveM servers with ox_inventory integration, featuring smooth animations, particle effects, and intuitive controls.

## 🚬 Features

### **Core Functionality**
- **Realistic Smoking Animations** - Smooth, natural smoking animations
- **Particle Effects** - Subtle smoke particles attached to player bones
- **Health System** - +2 health per puff (configurable)
- **Puff Counter** - Tracks smoking progress with auto-drop after 20 puffs
- **Multiple Smokeable Items** - Support for cigarettes, joints, and custom items

### **Visual Effects**
- **Dynamic Smoke Particles** - Using `exp_grd_bzgas_smoke` with bone attachment
- **Glowing Cherry Effect** - Realistic cigarette end illumination
- **Prop Attachment** - Cigarette props properly attached to hands
- **Walking Support** - Smoke while walking with flag 50 animations

### **Controls**
- **E Key** - Take a puff (same as `/smoke` command)
- **X Key** - Drop cigarette instantly
- **Command Support** - `/smoke` command for manual puffs

## 📋 Requirements

- **FiveM Server** - Latest version recommended
- **ox_inventory** - For item management and usage
- **QBCore/ESX** - Optional (for notifications and framework integration)

## 🛠️ Installation

1. **Download the Resource**
   ```bash
   # Clone or download to your resources folder
   cd resources/[real]/moorssmoke
   ```

2. **Configure ox_inventory Items**
   Add to `ox_inventory/data/items.lua`:
   ```lua
   ['black_cigs'] = {
       label = 'Black Cigarettes',
       weight = 100,
       client = {
           export = 'moorssmoke.useItem',
           anim = { dict = 'amb@world_human_smoking@male@idle_a', clip = 'idle_a' },
           prop = { model = 'prop_cs_ciggy_01', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
       }
   },
   ['silver_cigs'] = {
       label = 'Silver Cigarettes',
       weight = 100,
       client = {
           export = 'moorssmoke.useItem',
           anim = { dict = 'amb@world_human_smoking@male@idle_a', clip = 'idle_a' },
           prop = { model = 'prop_cs_ciggy_01', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
       }
   },
   ['royal_cigs'] = {
       label = 'Royal Cigarettes',
       weight = 100,
       client = {
           export = 'moorssmoke.useItem',
           anim = { dict = 'amb@world_human_smoking@male@idle_a', clip = 'idle_a' },
           prop = { model = 'prop_cs_ciggy_01', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
       }
   },
   ['joint'] = {
       label = 'Joint',
       weight = 100,
       client = {
           export = 'moorssmoke.useItem',
           anim = { dict = 'amb@world_human_smoking@male@idle_a', clip = 'idle_a' },
           prop = { model = 'p_joint02', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) }
       }
   }
   ```

3. **Add to server.cfg**
   ```cfg
   ensure moorssmoke
   ```

4. **Restart Server**
   ```
   restart moorssmoke
   ```

## ⚙️ Configuration

### **Config.lua Setup**
```lua
Config = {}

-- Smokeable items configuration
Config.Smokeable = {
    ['black_cigs'] = {
        prop = 'prop_cs_ciggy_01',
        bone = 28422,
        offset = vec3(0.0, 0.0, 0.0),
        rotation = vec3(0.0, 0.0, 0.0),
        animation = 'amb@world_human_smoking@male@idle_a',
        animDict = 'idle_a',
        healthBonus = 2,
        maxPuffs = 20
    },
    ['silver_cigs'] = {
        prop = 'prop_cs_ciggy_01',
        bone = 28422,
        offset = vec3(0.0, 0.0, 0.0),
        rotation = vec3(0.0, 0.0, 0.0),
        animation = 'amb@world_human_smoking@male@idle_a',
        animDict = 'idle_a',
        healthBonus = 2,
        maxPuffs = 20
    },
    ['royal_cigs'] = {
        prop = 'prop_cs_ciggy_01',
        bone = 28422,
        offset = vec3(0.0, 0.0, 0.0),
        rotation = vec3(0.0, 0.0, 0.0),
        animation = 'amb@world_human_smoking@male@idle_a',
        animDict = 'idle_a',
        healthBonus = 2,
        maxPuffs = 20
    },
    ['joint'] = {
        prop = 'p_joint02',
        bone = 28422,
        offset = vec3(0.0, 0.0, 0.0),
        rotation = vec3(0.0, 0.0, 0.0),
        animation = 'amb@world_human_smoking@male@idle_a',
        animDict = 'idle_a',
        healthBonus = 5,
        maxPuffs = 15
    }
}

-- Particle settings
Config.Particles = {
    smokeEffect = 'exp_grd_bzgas_smoke',
    smokeAsset = 'core',
    smokeScale = 0.1,
    smokeDuration = 3000,
    smokeBones = {20279, 31086} -- Mouth and head bones
}

-- Cherry light settings
Config.CherryLight = {
    enabled = true,
    color = {255, 100, 50}, -- RGB values
    intensity = 50.0,
    range = 2.0
}
```

## 🎮 Usage

### **Basic Smoking**
1. **Open Inventory** - Use your inventory key (usually F2)
2. **Select Smokeable Item** - Choose cigarettes, joints, etc.
3. **Use Item** - Click to start smoking
4. **Take Puffs** - Press **E** key repeatedly
5. **Drop Cigarette** - Press **X** key or wait for auto-drop

### **Controls**
- **E Key** - Take a puff (increases puff counter, adds health)
- **X Key** - Drop cigarette immediately
- **/smoke** - Alternative command to take a puff

### **Visual Feedback**
- **Smoke Particles** - Realistic smoke from mouth area
- **Cherry Glow** - Glowing cigarette end
- **Notifications** - Puff counter and status updates
- **Health Increase** - +2 HP per puff (configurable)

## 🔧 Technical Details

### **Particle System**
- **Asset**: `core` particle system
- **Effect**: `exp_grd_bzgas_smoke` (subtle smoke)
- **Attachment**: Bone-based (20279, 31086)
- **Scale**: 0.1 (realistic cigarette smoke)
- **Duration**: 3 seconds with proper cleanup

### **Animation System**
- **Dictionary**: `amb@world_human_smoking@male@idle_a`
- **Clip**: `idle_a` for continuous smoking
- **Flag 50**: Enables walking while smoking
- **Drag Animation**: `amb@world_human_smoking@male@idle_a` with `idle_c`

### **Prop Attachment**
- **Cigarette Props**: `prop_cs_ciggy_01`, `p_joint02`
- **Bone**: 28422 (right hand)
- **Offset**: Configurable per item type
- **Collision**: Disabled for smooth movement

## 🐛 Troubleshooting

### **Common Issues**

**Smoke not visible?**
- Check particle asset loading in console
- Verify smoke scale isn't too small
- Ensure player is in smoking state

**Animation not playing?**
- Verify animation dictionary is loaded
- Check if player is in a vehicle
- Ensure prop is properly attached

**Health not increasing?**
- Verify health system integration
- Check if max health is reached
- Ensure puff counter is working

**Controls not responding?**
- Check key binding conflicts
- Verify smoking state is active
- Look for console errors

### **Debug Mode**
Enable debug output by checking console for:
```
[Moorssmoke DEBUG] E key pressed!
[Moorssmoke DEBUG] QTM SMOKE CREATED: [particle_id]
[Moorssmoke DEBUG] Starting smoking via usedItem event
```

## 🔄 Updates & Changelog

### **v1.0.0 - Initial Release**
- Basic smoking functionality
- ox_inventory integration
- Particle effects system
- Health bonus system
- Key controls (E/X)

### **v1.1.0 - Enhanced Features**
- Improved particle system (QTM method)
- Better smoke visibility
- Cherry light effects
- Walking while smoking
- Enhanced animations
- Auto-drop after max puffs

## 🤝 Contributing

Feel free to submit issues, feature requests, or pull requests to improve the smoking system!

## 📄 License

This resource is open-source. Feel free to modify and distribute as needed.

## 🙏 Credits

- **Particle Effects** - Based on QTM-Smoking methodology
- **Animation System** - GTA V native animations
- **Framework Integration** - ox_inventory compatibility
- **Community Feedback** - Thanks to all testers and contributors

---

**Enjoy realistic smoking in your FiveM server! 🚬💨**
