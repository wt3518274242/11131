//
// HPKWebView.m
//
// Copyright (c) 2019 dequanzhu
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
//


#import "HPKWebView.h"
#import "WKWebView + HPKExtension.h"
#import "WKWebView + HPKReusable.h"
#import "WKWebView + HPKDelegateExtension.h"
#import "_HPKUtils.h"

@implementation HPKWebView

IMP_HPKViewProtocol()

- (void)dealloc {
    HPKInfoLog(@"HPKWebView:dealloc 开始 class:%@", NSStringFromClass([self class]));
    
    // 校正解绑时序：先停止加载，再移除 KVO，最后置空 delegate
    [self stopLoading];
    
    // 移除 scrollView 上的所有 KVO 观察者
    [self.scrollView safeRemoveAllObserver];
    
    // 移除所有 navigation delegate
    [self removeAllSecondaryNavigationDelegates];
    [self setMainNavigationDelegate:nil];
    
    // 置空 delegate
    [super setNavigationDelegate:nil];
    [super setUIDelegate:nil];
    self.scrollView.delegate = nil;
    
    // 重置 scrollView 状态
    self.scrollView.contentOffset = CGPointZero;
    if (!CGSizeEqualToSize(self.scrollView.contentSize, CGSizeZero)) {
        self.scrollView.contentSize = CGSizeZero;
    }
    
    HPKInfoLog(@"HPKWebView:dealloc 完成 class:%@", NSStringFromClass([self class]));
}

- (void)setInvalidForReuse:(BOOL)invalidForReuse {
    [super setInvalid:invalidForReuse];
    HPKInfoLog(@"HPKWebView:设置失效标记 class:%@, invalid:%@",
               NSStringFromClass([self class]), invalidForReuse ? @"YES" : @"NO");
}

- (BOOL)invalidForReuse {
    return [super invalid];
}

- (void)componentViewWillLeavePool {
    [super componentViewWillLeavePool];
    HPKInfoLog(@"HPKWebView:离开回收池 class:%@, reusedTimes:%ld",
               NSStringFromClass([self class]), (long)self.reusedTimes);
}

- (void)componentViewWillEnterPool {
    HPKInfoLog(@"HPKWebView:进入回收池 class:%@, 开始清理...", NSStringFromClass([self class]));
    
    // 校正解绑时序：先移除 KVO，再移除 delegate
    [self.scrollView safeRemoveAllObserver];
    
    // 移除所有 navigation delegate
    [self removeAllSecondaryNavigationDelegates];
    [self setMainNavigationDelegate:nil];
    
    // 调用父类方法进行进一步清理
    [super componentViewWillEnterPool];
    
    HPKInfoLog(@"HPKWebView:进入回收池完成 class:%@", NSStringFromClass([self class]));
}

- (void)clearBackForwardList {
    [super _clearBackForwardList];
}

- (void)safeAsyncEvaluateJavaScriptString:(NSString *)script {
    [super _safeAsyncEvaluateJavaScriptString:script];
}

- (void)safeAsyncEvaluateJavaScriptString:(NSString *)script completionBlock:(HPKWebViewJSCompletionBlock)block {
    [super _safeAsyncEvaluateJavaScriptString:script completionBlock:block];
}

- (void)setCookieWithName:(NSString *)name
                    value:(NSString *)value
                   domain:(NSString *)domain
                     path:(NSString *)path
              expiresDate:(NSDate *)expiresDate
          completionBlock:(HPKWebViewJSCompletionBlock)completionBlock {
    [super _setCookieWithName:name value:value domain:domain path:path expiresDate:expiresDate completionBlock:completionBlock];
}

- (void)deleteCookiesWithName:(NSString *)name completionBlock:(HPKWebViewJSCompletionBlock)completionBlock {
    [super _deleteCookiesWithName:name completionBlock:completionBlock];
}

- (NSSet<NSString *> *)getAllCustomCookiesName {
    return [super _getAllCustomCookiesName];
}

- (void)deleteAllCustomCookies {
    [super _deleteAllCustomCookies];
}

- (void)useExternalNavigationDelegateAndWithDefaultUIDelegate:(BOOL)useDefaultUIDelegate {
    [super _useExternalNavigationDelegateAndWithDefaultUIDelegate:useDefaultUIDelegate];
}

- (void)setMainNavigationDelegate:(NSObject<WKNavigationDelegate> *)mainDelegate {
    [super _setMainNavigationDelegate:mainDelegate];
}

- (void)addSecondaryNavigationDelegate:(NSObject<WKNavigationDelegate> *)delegate {
    [super _addSecondaryNavigationDelegate:delegate];
}

- (void)removeSecondaryNavigationDelegate:(NSObject<WKNavigationDelegate> *)delegate {
    [super _removeSecondaryNavigationDelegate:delegate];
}

- (void)removeAllSecondaryNavigationDelegates {
    [super _removeAllSecondaryNavigationDelegates];
}

- (CGFloat)componentHeight {
    return self.scrollView.contentSize.height;
}

- (UIScrollView *)componentInnerScrollView {
    return self.scrollView;
}

@end
