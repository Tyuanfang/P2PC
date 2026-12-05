package a90pn.p2pc.mixin;

import a90pn.p2pc.client.SocialScreenBadge;
import net.minecraft.client.gui.screens.social.SocialInteractionsScreen;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

/**
 * 社交界面注入：界面绘制结束后追加 P2PC 列表行。
 * 26.3 起绘制入口由 {@code render} 改为 {@code extractRenderState}；方法名统一用官方名
 * （Fabric 由 Loom 重映射，Forge 1.20.2+ 与 NeoForge 运行时均为官方名）。
 */
@Mixin(SocialInteractionsScreen.class)
public abstract class SocialInteractionsScreenMixin {

    //? if <26.3 {
    @Inject(method = "render", at = @At("TAIL"))
    private void p2pc$drawRows(
            net.minecraft.client.gui.GuiGraphics graphics,
            int mouseX,
            int mouseY,
            float partialTick,
            CallbackInfo callback) {
        SocialScreenBadge.draw(graphics, (net.minecraft.client.gui.screens.Screen) (Object) this);
    }
    //?} else {
    /*@Inject(method = "extractRenderState", at = @At("TAIL"))
    private void p2pc$drawRows(
            net.minecraft.client.gui.GuiGraphicsExtractor graphics,
            int mouseX,
            int mouseY,
            float partialTick,
            CallbackInfo callback) {
        SocialScreenBadge.draw(graphics, (net.minecraft.client.gui.screens.Screen) (Object) this);
    }
    *///?}
}
