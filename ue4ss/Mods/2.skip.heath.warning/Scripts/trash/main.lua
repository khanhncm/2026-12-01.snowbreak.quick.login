local function LogWidgetState(Tag, Widget)                                                       -- Helper to log a widget's validity, name, viewport, and visibility state
  if not Widget or not Widget:IsValid() then                                                     -- Check if the widget reference is nil or invalid
    print(string.format("[SkipWarning] %s: invalid widget\n", Tag))                              -- Log that the widget is invalid
    return                                                                                       -- Exit early if invalid
  end                                                                                            -- End of validity check
  local Name = Widget:GetFullName()                                                              -- Get the widget's full UObject name
  local InViewport = Widget:IsInViewport()                                                       -- Check whether the widget is currently in the viewport
  local Visibility = Widget:GetVisibility()                                                      -- Get the widget's current visibility enum value
  print(string.format("[SkipWarning] %s: %s | InViewport=%s | Visibility=%s\n", Tag, Name, tostring(InViewport), tostring(Visibility))) -- Print the formatted widget state
end                                                                                              -- End of LogWidgetState

local function OnAddToViewportPre(Context)                                                       -- Pre-hook callback before a widget is added to viewport
  local Widget = Context:get()                                                                   -- Get the UserWidget instance from the hook context
  if not Widget or not Widget:IsValid() then return end                                          -- Exit if the widget reference is nil or invalid
  local Name = Widget:GetFullName()                                                              -- Get the widget's full UObject name
  if string.find(Name, "umg_launch_img_C", 1, true) then                                         -- Check if it is the launch warning widget
    LogWidgetState("PreAddToViewport(LaunchImg)", Widget)                                        -- Log LaunchImg state before AddToViewport
  elseif string.find(Name, "umg_startup_C", 1, true) then                                        -- Check if it is the startup widget
    LogWidgetState("PreAddToViewport(Startup)", Widget)                                          -- Log Startup state before AddToViewport
  end                                                                                            -- End of widget name check
end                                                                                              -- End of OnAddToViewportPre

local function OnAddToViewportPost(Context)                                                      -- Post-hook callback after a widget is added to viewport
  local Widget = Context:get()                                                                   -- Get the UserWidget instance from the hook context
  if not Widget or not Widget:IsValid() then return end                                          -- Exit if the widget reference is nil or invalid
  local Name = Widget:GetFullName()                                                              -- Get the widget's full UObject name
  if not string.find(Name, "umg_launch_img_C", 1, true) then return end                          -- Exit if this is not the launch warning widget
  LogWidgetState("PostAddToViewport(BeforeSkip)", Widget)                                        -- Log widget state before skipping
  Widget:SetVisibility(2)                                                                        -- Hide the widget (2 = Collapsed)
  Widget:RemoveFromParent()                                                                      -- Detach the widget from the viewport/parent
  local OkEnd, ErrEnd = pcall(function() Widget:EndPlay() end)                                   -- Safely call EndPlay and capture success/error
  print(string.format("[SkipWarning] EndPlay: ok=%s err=%s bEndFlag=%s\n", tostring(OkEnd), tostring(ErrEnd), tostring(Widget.bEndFlag))) -- Log EndPlay result and bEndFlag
  local OkCast, ErrCast = pcall(function() Widget.OnCompleted:Broadcast() end)                   -- Safely broadcast OnCompleted and capture success/error
  print(string.format("[SkipWarning] OnCompleted:Broadcast: ok=%s err=%s\n", tostring(OkCast), tostring(ErrCast))) -- Log OnCompleted:Broadcast result
  LogWidgetState("PostAddToViewport(AfterSkip)", Widget)                                         -- Log widget state after skipping
end                                                                                              -- End of OnAddToViewportPost

print("[SkipWarning] Initializing mod\n")                                                        -- Log mod initialization
local PreId, PostId = RegisterHook("/Script/UMG.UserWidget:AddToViewport", OnAddToViewportPre, OnAddToViewportPost) -- Hook UserWidget:AddToViewport with pre and post callbacks
print(string.format("[SkipWarning] Registered AddToViewport hook: PreId=%s PostId=%s\n", tostring(PreId), tostring(PostId))) -- Log the registered hook IDs
