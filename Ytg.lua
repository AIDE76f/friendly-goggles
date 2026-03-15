local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- إنشاء الواجهة الرئيسية
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local PriceInput = Instance.new("TextBox")
local SearchBtn = Instance.new("TextButton")
local CarList = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")

-- حماية السكربت
ScreenGui.Name = "CarPriceScannerV2"
local success, err = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not success then
    ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- تصميم النافذة الرئيسية
MainFrame.Name = "Main"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.Size = UDim2.new(0, 300, 0, 420)
MainFrame.Active = true
MainFrame.Draggable = true 

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

-- العنوان
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Font = Enum.Font.GothamBold
Title.Text = "🚗 رادار الأسعار الذكي 🚗"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 20

-- مربع إدخال السعر
PriceInput.Parent = MainFrame
PriceInput.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
PriceInput.Position = UDim2.new(0.05, 0, 0.14, 0)
PriceInput.Size = UDim2.new(0.9, 0, 0, 40)
PriceInput.Font = Enum.Font.Gotham
PriceInput.PlaceholderText = "أدخل السعر هنا (مثال: 100000)"
PriceInput.Text = ""
PriceInput.TextColor3 = Color3.fromRGB(255, 255, 255)
PriceInput.TextSize = 16
local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 8)
InputCorner.Parent = PriceInput

-- زر البحث
SearchBtn.Parent = MainFrame
SearchBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SearchBtn.Position = UDim2.new(0.05, 0, 0.26, 0)
SearchBtn.Size = UDim2.new(0.9, 0, 0, 40)
SearchBtn.Font = Enum.Font.GothamBold
SearchBtn.Text = "بحث عن الأسعار"
SearchBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBtn.TextSize = 18
local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 8)
BtnCorner.Parent = SearchBtn

-- قائمة السيارات
CarList.Parent = MainFrame
CarList.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
CarList.Position = UDim2.new(0.05, 0, 0.38, 0)
CarList.Size = UDim2.new(0.9, 0, 0.58, 0)
CarList.CanvasSize = UDim2.new(0, 0, 0, 0)
CarList.ScrollBarThickness = 5
local ListCorner = Instance.new("UICorner")
ListCorner.CornerRadius = UDim.new(0, 8)
ListCorner.Parent = CarList

UIListLayout.Parent = CarList
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

---------------------------------------------------------
-- محرك البحث الذكي
---------------------------------------------------------
local isSearching = false
local targetPrice = 0

-- دالة لاستخراج السعر بأكثر من طريقة
local function getCarPrice(model)
    -- البحث عن أي قيمة IntValue أو NumberValue داخل الموديل
    for _, child in pairs(model:GetDescendants()) do
        if child:IsA("IntValue") or child:IsA("NumberValue") then
            local lowerName = string.lower(child.Name)
            if lowerName == "price" or lowerName == "cost" or lowerName == "value" then
                return tonumber(child.Value)
            end
        elseif child:IsA("StringValue") then
            local lowerName = string.lower(child.Name)
            if lowerName == "price" or lowerName == "cost" then
                -- تحويل النص إلى رقم (إزالة علامة $ أو الفواصل)
                local cleanText = string.gsub(child.Value, "[^%d]", "")
                return tonumber(cleanText)
            end
        end
    end
    
    -- فحص خصائص الموديل (Attributes)
    local attributes = model:GetAttributes()
    for name, value in pairs(attributes) do
        if string.lower(name) == "price" or string.lower(name) == "cost" then
            return tonumber(value)
        end
    end
    
    return nil
end

local function refreshList()
    -- مسح السيارات القديمة
    for _, child in pairs(CarList:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end

    local carsFound = 0
    local yOffset = 0
    
    -- البحث في كل مجلدات الـ workspace (بحث شامل لتجنب خطأ المجلدات)
    for _, folder in pairs(workspace:GetChildren()) do
        -- التأكد أنه مجلد أو موديل يحتوي على موديلات أخرى
        if folder:IsA("Folder") or folder:IsA("Model") then
            for _, car in pairs(folder:GetChildren()) do
                if car:IsA("Model") then
                    local price = getCarPrice(car)
                    if price and price >= targetPrice then
                        carsFound = carsFound + 1
                        
                        local CarLabel = Instance.new("TextLabel")
                        CarLabel.Parent = CarList
                        CarLabel.BackgroundColor3 = Color3.fromRGB(55, 55, 60)
                        CarLabel.Size = UDim2.new(0.95, 0, 0, 35)
                        CarLabel.Font = Enum.Font.Gotham
                        CarLabel.Text = string.format("%s | %s$", car.Name, tostring(price))
                        CarLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
                        CarLabel.TextSize = 14

                        local LabelCorner = Instance.new("UICorner")
                        LabelCorner.CornerRadius = UDim.new(0, 6)
                        LabelCorner.Parent = CarLabel
                        
                        yOffset = yOffset + 43
                    end
                end
            end
        end
    end
    
    CarList.CanvasSize = UDim2.new(0, 0, 0, yOffset)
    return carsFound
end

-- عند الضغط على زر البحث
SearchBtn.MouseButton1Click:Connect(function()
    local inputNum = tonumber(PriceInput.Text)
    if inputNum then
        targetPrice = inputNum
        SearchBtn.Text = "جاري البحث..."
        SearchBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 0)
        
        local foundCount = refreshList()
        
        if foundCount == 0 then
            SearchBtn.Text = "لم أجد سيارات بهذا السعر!"
            SearchBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            isSearching = false
            task.wait(2)
            if not isSearching then
                SearchBtn.Text = "بحث عن الأسعار"
                SearchBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
            end
        else
            isSearching = true
            SearchBtn.Text = "مفعل: وجدنا " .. foundCount .. " سيارات"
            SearchBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
        end
    else
        PriceInput.Text = ""
        PriceInput.PlaceholderText = "رجاءً أدخل رقماً صحيحاً!"
    end
end)

-- حلقة لتحديث الواجهة تلقائياً
task.spawn(function()
    while task.wait(3) do -- تم زيادتها لـ 3 ثواني لتخفيف اللاج بسبب البحث الواسع
        if isSearching then
            local count = refreshList()
            if count > 0 then
                SearchBtn.Text = "مفعل: وجدنا " .. count .. " سيارات"
            else
                SearchBtn.Text = "تم بيعها/اختفت. جاري البحث..."
            end
        end
    end
end)
