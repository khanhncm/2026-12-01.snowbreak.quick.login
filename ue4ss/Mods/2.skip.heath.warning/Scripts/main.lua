local PreId, PostId                                                                              -- Store hook IDs so we can unregister later
local function OnAddToViewportPost(Context)                                                      -- Post-hook callback when a widget is added to viewport
  local Widget = Context:get()                                                                   -- Get the UserWidget instance from the hook context
  if not Widget or not Widget:IsValid() then return end                                          -- Exit if the widget reference is nil or invalid
  if not string.find(Widget:GetFullName(), "umg_launch_img_C", 1, true) then return end          -- Exit if this is not the launch warning widget
  Widget:SetVisibility(2)                                                                        -- Hide the widget (2 = Collapsed)
  Widget:RemoveFromParent()                                                                      -- Detach the widget from the viewport/parent
  pcall(function() Widget:EndPlay() end)                                                         -- Safely trigger EndPlay if the widget implements it
  pcall(function() Widget.OnCompleted:Broadcast() end)                                           -- Safely broadcast OnCompleted so game flow continues
  UnregisterHook("/Script/UMG.UserWidget:AddToViewport", PreId, PostId)                          -- Remove the hook after skipping once
end                                                                                              -- End of OnAddToViewportPost callback
PreId, PostId = RegisterHook("/Script/UMG.UserWidget:AddToViewport", function() end, OnAddToViewportPost) -- Hook UserWidget:AddToViewport with an empty pre-hook and our post-hook
