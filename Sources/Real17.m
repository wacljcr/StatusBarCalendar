}if(g.state==3)scSaveUI(self.center,self.scale);
}
-(void)scLong:(UILongPressGestureRecognizer*)g{CGPoint p=[g locationInView:self.superview];
if(g.state==1){self.dragging=YES;
self.dragStart=p;
self.centerStart=self.center;
}if(self.dragging&&(g.state==2||g.state==3)){self.center=CGPointMake(self.centerStart.x+p.x-self.dragStart.x,self.centerStart.y+p.y-self.dragStart.y);
if(g.state==3){self.dragging=NO;
scSaveUI(self.center,self.scale);
}}}
