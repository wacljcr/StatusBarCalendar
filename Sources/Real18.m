@end
static UIWindowScene *scScene(void){for(UIScene *s in UIApplication.sharedApplication.connectedScenes)if([s isKindOfClass:UIWindowScene.class]&&s.activationState==UISceneActivationStateForegroundActive)return (UIWindowScene*)s;
return nil;
}
static void scShow(UIWindowScene *scene){dispatch_async(dispatch_get_main_queue(),^{if(scWindow)return;
NSDictionary *u=scUI();
CGFloat scale=[u[@"scale"] doubleValue];
if(scale<.7||scale>1.5)scale=1;
