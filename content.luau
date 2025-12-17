local Players = game:GetService("Players")
local private, public = {}, {}

function public.new(baseValue) --// constructor
    local state = setmetatable({}, {
      __index = private,
   })

   state.__callbacks = {}
   state.__value = baseValue
   state.firstCall = nil
   state.alwaysProtect = false

    return state :: typeof(private)
end

function private:setFirstCall(callback)
   self.firstCall = callback

   return self :: state
end

function public.forAttribute(instance: Instance, index: string)
   local myState = public.new(instance:GetAttribute(index))
   myState:connectToAttribute(instance, index)
   return myState
end

function private:set(newValue: any)
   if self.firstCall then
      local canChangeValue = self.firstCall(self)
      if not canChangeValue then return end
   end

   self.__value = newValue

   for _, callback in self.__callbacks do
      if self.alwaysProtect then
         task.spawn(function()
            pcall(callback, newValue)
         end)
         continue
      end
      task.spawn(callback, newValue)
   end
end

function private:get()
   return self.__value
end

function private:observe(callback: (newValue: any)->nil)
   self.__callbacks[callback] = callback

   return {
      remove = function()
         self.__callbacks[callback] = nil
      end,
   
   }
end

function private:connectToAttribute(instance: Instance, index: string, callback: any): RBXScriptConnection
   local connection = instance:GetAttributeChangedSignal(index):Connect(function()
      callback(instance:GetAttribute(index))
   end)
   
   return connection
end

function private:remove()
   table.clear(self.__callbacks)
   setmetatable(self, {
      __newindex = function()
         return warn("table is destroyed")
      end,
      __index = function()
         return warn("table is destroyed")
      end
   })
   table.clear(self)

   task.delay(3, function()
      setmetatable(self, nil)
   end)
end

export type state = typeof(private)

return public
