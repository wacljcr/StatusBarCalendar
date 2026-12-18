UIPinchGestureRecognizer *p=[[UIPinchGestureRecognizer alloc]initWithTarget:self action:@selector(scPinch:)];
[self addGestureRecognizer:p];
UILongPressGestureRecognizer *l=[[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(scLong:)];
l.minimumPressDuration=.45;
l.cancelsTouchesInView=NO;
[self addGestureRecognizer:l];
