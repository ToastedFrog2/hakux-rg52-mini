/* Indexed lists and indexed strips with no intervening state changes can share
 * one Vulkan draw. Contiguous 16-bit lists merge in place; non-contiguous lists
 * and indexed strips merge into batch.c's per-slot 32-bit index buffer.
 */
#ifndef HAKUX_XBOX2_INDEX_BATCH_H
#define HAKUX_XBOX2_INDEX_BATCH_H
#include "hw/xbox/hle/vk/guest_ram.h"

typedef struct HakuxIndexBatch {
    VkCommandBuffer cb;
    VkPrimitiveTopology prim;
    uint32_t count, first;
    int32_t base;
    uint32_t istart, n;
    uint32_t draws;
    bool enabled;
} HakuxIndexBatch;
static HakuxIndexBatch g_xbox2_index;

static bool xbox2_put_idx16(uint32_t first, uint32_t count, int32_t base, bool restart)
{
    if (!g_b.on || !g_harena.map || base < 0) return false;
    uint32_t need = count + (restart ? 1 : 0);
    if (g_b.pos + need > SLOT_INDICES) return false;
    if (((uint64_t)first + count) * 2 > g_harena.alloc.size) return false;
    const uint16_t *src = (const uint16_t *)(g_harena.map + (size_t)first * 2);
    uint32_t *dst = g_b.map + g_b.slot_base + g_b.pos;
    if (restart) {
        *dst++ = RESTART;
    }
    uint32_t ubase = (uint32_t)base;
    for (uint32_t i = 0; i < count; i++) {
        dst[i] = ubase + src[i];
    }
    g_b.pos += need;
    g_xbox2_index.n += need;
    return true;
}

static void xbox2_index_flush(void)
{
    if (!g_xbox2_index.cb) return;
    VkCommandBuffer cb = g_xbox2_index.cb;
    g_xbox2_index.cb = VK_NULL_HANDLE;
    if (g_xbox2_index.n == 0) {
        R.vkCmdDrawIndexed(cb, g_xbox2_index.count, 1,
                           g_xbox2_index.first, g_xbox2_index.base, 0);
    } else {
        bool is_strip = (g_xbox2_index.prim == VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP ||
                         g_xbox2_index.prim == VK_PRIMITIVE_TOPOLOGY_LINE_STRIP);
        R.vkCmdBindIndexBuffer(cb, g_b.buf, (VkDeviceSize)g_xbox2_index.istart * 4, VK_INDEX_TYPE_UINT32);
        if (is_strip) R.vkCmdSetPrimitiveRestartEnable(cb, VK_TRUE);
        R.vkCmdDrawIndexed(cb, g_xbox2_index.n, 1, 0, 0, 0);
        if (is_strip) R.vkCmdSetPrimitiveRestartEnable(cb, VK_FALSE);
        hle_draw_ibuf_lost();
    }
    if (g_xbox2_index.draws > 1) {
        g_b.batches++;
        g_b.merged += g_xbox2_index.draws;
    }
    g_xbox2_index.n = 0;
}

/* Called before the draw path checks its index-buffer binding: a held strip
 * can replace that binding as it flushes. An indexed list uses that binding.
 */
void hle_batch_prepare_indexed(VkCommandBuffer cb)
{
    if (g_b.cb == cb && cb) flush();
}

bool hle_batch_draw_indexed(VkCommandBuffer cb, VkPrimitiveTopology prim,
                          uint32_t count, uint32_t first, int32_t base)
{
    bool is_strip = (prim == VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP ||
                     prim == VK_PRIMITIVE_TOPOLOGY_LINE_STRIP);
    unsigned width = prim == VK_PRIMITIVE_TOPOLOGY_TRIANGLE_LIST ? 3 :
                     prim == VK_PRIMITIVE_TOPOLOGY_LINE_LIST ? 2 :
                     prim == VK_PRIMITIVE_TOPOLOGY_POINT_LIST ? 1 : 0;
    if (!g_xbox2_index.enabled || !cb || !count || first > UINT32_MAX - count) return false;
    if (width) {
        if (count % width != 0) return false;
    } else if (is_strip) {
        if (!g_b.on || count < (prim == VK_PRIMITIVE_TOPOLOGY_TRIANGLE_STRIP ? 3u : 2u)) return false;
    } else {
        return false;
    }
    if (g_xbox2_index.cb == cb && g_xbox2_index.prim == prim) {
        if (width && g_xbox2_index.n == 0 && g_xbox2_index.base == base &&
            g_xbox2_index.first + g_xbox2_index.count == first) {
            g_xbox2_index.count += count;
            g_xbox2_index.draws++;
            return true;
        }
        if (g_b.on && base >= 0 && g_xbox2_index.base >= 0) {
            uint32_t saved_pos = g_b.pos;
            if (g_xbox2_index.n == 0) {
                g_xbox2_index.istart = g_b.slot_base + g_b.pos;
                if (!xbox2_put_idx16(g_xbox2_index.first, g_xbox2_index.count, g_xbox2_index.base, false)) {
                    g_b.pos = saved_pos;
                    g_xbox2_index.n = 0;
                    xbox2_index_flush();
                    goto start;
                }
            }
            uint32_t pos2 = g_b.pos, n2 = g_xbox2_index.n;
            if (xbox2_put_idx16(first, count, base, is_strip)) {
                g_xbox2_index.draws++;
                return true;
            }
            g_b.pos = pos2;
            g_xbox2_index.n = n2;
        }
    }
    xbox2_index_flush();
start:
    hle_batch_prepare_indexed(cb);
    g_xbox2_index.cb = cb;
    g_xbox2_index.prim = prim;
    g_xbox2_index.count = count;
    g_xbox2_index.first = first;
    g_xbox2_index.base = base;
    g_xbox2_index.n = 0;
    g_xbox2_index.draws = 1;
    return true;
}
#endif
