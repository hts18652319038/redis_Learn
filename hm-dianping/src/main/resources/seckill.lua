-- 1. 参数列表
local voucherId = ARGV[1]
local userId = ARGV[2]
local orderId = ARGV[3]

-- 2. 数据 key
local stockKey = 'seckill:stock:' .. voucherId
local orderKey = 'seckill:order:' .. voucherId
local streamKey = 'stream.orders'

-- 3. 判断用户是否已经下单
if redis.call('sismember', orderKey, userId) == 1 then
    return 2
end

-- 4. 判断库存是否充足
local stock = redis.call('get', stockKey)
if stock == false then
    return 1
end

stock = tonumber(stock)
if stock == nil or stock <= 0 then
    return 1
end

-- 5. 扣库存
redis.call('incrby', stockKey, -1)

-- 6. 保存已下单用户
redis.call('sadd', orderKey, userId)

-- 7. 发送消息到 Stream
redis.call(
    'xadd',
    streamKey,
    '*',
    'userId', userId,
    'voucherId', voucherId,
    'id', orderId
)

return 0
