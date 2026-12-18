@property BOOL dragging;

@end
@implementation SCPanel
-(id)initWithFrame:(CGRect)f{if((self=[super initWithFrame:f])){self.backgroundColor=UIColor.secondarySystemBackgroundColor;
self.layer.cornerRadius=16;
self.clipsToBounds=YES;
self.userInteractionEnabled=YES;
NSDictionary *u=scUI();
self.scale=[u[@"scale"] doubleValue];
if(self.scale<.7||self.scale>1.5)self.scale=1;
[self build];
