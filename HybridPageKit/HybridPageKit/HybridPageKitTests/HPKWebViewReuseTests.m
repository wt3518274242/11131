//
// HPKWebViewReuseTests.m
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


#import <XCTest/XCTest.h>
#import "HPKPageManager.h"
#import "WKWebView + HPKReusable.h"
#import "HPKWebViewPool.h"

@interface TestWebView : HPKWebView
@end
@implementation TestWebView
@end

@interface HPKWebViewReuseTests : XCTestCase

@property (nonatomic, weak, readwrite) HPKWebView *webView1;
@property (nonatomic, weak, readwrite) HPKWebView *webView2;
@property (nonatomic, weak, readwrite) HPKWebView *webView3;

@property (nonatomic, strong, readwrite) XCTestExpectation *expectation;

@end

@implementation HPKWebViewReuseTests

- (void)setUp {
    [super setUp];
    // 清理之前可能存在的复用 WebView
    [[HPKPageManager sharedInstance] clearAllReusableWebViews];
}

- (void)tearDown {
    [super tearDown];
    // 清理测试后的复用 WebView
    [[HPKPageManager sharedInstance] clearAllReusableWebViews];
}

#pragma mark - 基础复用测试

- (void)testReusableWebView {
    //常规取
    _webView1 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(_webView1);
    XCTAssertTrue([_webView1 isMemberOfClass:[TestWebView class]]);

    _webView2 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[HPKWebView class] webViewHolder:self];
    XCTAssertNotNil(_webView2);
    XCTAssertTrue([_webView2 isMemberOfClass:[HPKWebView class]]);
    XCTAssertNotEqualObjects(_webView1, _webView2);

    //回收
    [[HPKPageManager sharedInstance] enqueueWebView:_webView1];
    _webView3 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertEqual(_webView3.reusedTimes, 2);
    XCTAssertEqualObjects(_webView1, _webView3);

    //回收
    [[HPKPageManager sharedInstance] enqueueWebView:_webView1];
    _webView3 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[HPKWebView class] webViewHolder:self];
    XCTAssertNotEqualObjects(_webView1, _webView3);

    //删除
    [[HPKPageManager sharedInstance] removeReusableWebView:_webView1];
    _webView3 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotEqualObjects(_webView1, _webView3);
    
    //invalid
    _webView3.invalid = YES;
    [[HPKPageManager sharedInstance] enqueueWebView:_webView3];
    _webView1 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotEqualObjects(_webView1, _webView3);
    
    //auto recyle
    NSObject *temHolder = [[NSObject alloc] init];
    _webView1 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:temHolder];
    temHolder = nil;
    _webView2 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertEqualObjects(_webView1, _webView2);
}

#pragma mark - WebView 复用残影与高度错位修复测试

- (void)testWebViewReuseScrollViewReset {
    // 测试：WebView 进入回收池时，scrollView 的 contentOffset 和 contentSize 是否正确重置
    
    HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(webView);
    
    // 模拟 WebView 加载内容后的状态
    webView.scrollView.contentOffset = CGPointMake(0, 100);
    webView.scrollView.contentSize = CGSizeMake(375, 2000);
    
    // 验证设置成功
    XCTAssertEqual(webView.scrollView.contentOffset.y, 100);
    XCTAssertEqual(webView.scrollView.contentSize.height, 2000);
    
    // 回收 WebView
    [[HPKPageManager sharedInstance] enqueueWebView:webView];
    
    // 从复用池重新获取
    HPKWebView *reusedWebView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(reusedWebView);
    XCTAssertEqualObjects(webView, reusedWebView);
    
    // 验证：contentOffset 应该被重置为 CGPointZero
    XCTAssertEqual(reusedWebView.scrollView.contentOffset.y, 0, @"WebView 复用时 contentOffset 应该被重置");
    
    // 验证：reusedTimes 应该递增
    XCTAssertEqual(reusedWebView.reusedTimes, 2, @"WebView 复用时 reusedTimes 应该递增");
}

- (void)testWebViewReuseDelegateCleanup {
    // 测试：WebView 进入回收池时，delegate 是否正确清理
    
    HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(webView);
    
    // 设置 delegate
    id mockDelegate = [[NSObject alloc] init];
    webView.scrollView.delegate = mockDelegate;
    
    // 验证设置成功
    XCTAssertEqual(webView.scrollView.delegate, mockDelegate);
    
    // 回收 WebView
    [[HPKPageManager sharedInstance] enqueueWebView:webView];
    
    // 从复用池重新获取
    HPKWebView *reusedWebView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(reusedWebView);
    XCTAssertEqualObjects(webView, reusedWebView);
    
    // 验证：scrollView.delegate 应该被重置为 nil
    XCTAssertNil(reusedWebView.scrollView.delegate, @"WebView 复用时 scrollView.delegate 应该被重置");
}

- (void)testWebViewReuseHolderObjectCleanup {
    // 测试：WebView 进入回收池时，holderObject 是否正确清理
    
    NSObject *holder = [[NSObject alloc] init];
    HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:holder];
    XCTAssertNotNil(webView);
    
    // 验证 holderObject 设置成功
    XCTAssertEqual(webView.holderObject, holder);
    
    // 回收 WebView
    [[HPKPageManager sharedInstance] enqueueWebView:webView];
    
    // 验证：holderObject 应该被重置为 nil
    XCTAssertNil(webView.holderObject, @"WebView 进入回收池时 holderObject 应该被重置");
}

- (void)testWebViewReuseScrollEnabledReset {
    // 测试：WebView 进入回收池时，scrollEnabled 是否正确重置
    
    HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(webView);
    
    // 禁用滚动
    webView.scrollView.scrollEnabled = NO;
    
    // 验证设置成功
    XCTAssertFalse(webView.scrollView.scrollEnabled);
    
    // 回收 WebView
    [[HPKPageManager sharedInstance] enqueueWebView:webView];
    
    // 从复用池重新获取
    HPKWebView *reusedWebView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(reusedWebView);
    XCTAssertEqualObjects(webView, reusedWebView);
    
    // 验证：scrollEnabled 应该被重置为 YES
    XCTAssertTrue(reusedWebView.scrollView.scrollEnabled, @"WebView 复用时 scrollEnabled 应该被重置为 YES");
}

#pragma mark - WebView 最大复用次数测试

- (void)testWebViewMaxReuseTimes {
    // 测试：WebView 达到最大复用次数时是否被正确移除
    
    // 设置最大复用次数为 2
    NSInteger originalMaxReuseTimes = [HPKPageManager sharedInstance].webViewMaxReuseTimes;
    [HPKPageManager sharedInstance].webViewMaxReuseTimes = 2;
    
    @try {
        // 第一次获取
        HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
        XCTAssertNotNil(webView);
        XCTAssertEqual(webView.reusedTimes, 1);
        
        // 回收后第二次获取
        [[HPKPageManager sharedInstance] enqueueWebView:webView];
        HPKWebView *webView2 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
        XCTAssertEqualObjects(webView, webView2);
        XCTAssertEqual(webView2.reusedTimes, 2);
        
        // 回收后，因为达到最大复用次数，应该被移除
        [[HPKPageManager sharedInstance] enqueueWebView:webView2];
        
        // 第三次获取应该是新的 WebView
        HPKWebView *webView3 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
        XCTAssertNotEqualObjects(webView2, webView3);
        XCTAssertEqual(webView3.reusedTimes, 1);
    } @finally {
        // 恢复原始设置
        [HPKPageManager sharedInstance].webViewMaxReuseTimes = originalMaxReuseTimes;
    }
}

#pragma mark - WebView 失效标记测试

- (void)testWebViewInvalidFlag {
    // 测试：WebView 标记为 invalid 后是否被正确移除
    
    HPKWebView *webView = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotNil(webView);
    
    // 标记为 invalid
    webView.invalid = YES;
    
    // 回收
    [[HPKPageManager sharedInstance] enqueueWebView:webView];
    
    // 重新获取应该是新的 WebView
    HPKWebView *webView2 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    XCTAssertNotEqualObjects(webView, webView2);
}

#pragma mark - 混排页回归测试

- (void)testHybridPageWebViewReuseFlow {
    // 模拟混排页的完整 WebView 复用流程
    
    NSObject *holder1 = [[NSObject alloc] init];
    HPKWebView *webView1 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:holder1];
    XCTAssertNotNil(webView1);
    XCTAssertEqual(webView1.reusedTimes, 1);
    
    // 模拟 WebView 使用
    webView1.scrollView.contentOffset = CGPointMake(0, 500);
    webView1.scrollView.contentSize = CGSizeMake(375, 1000);
    
    // 模拟 holder 释放（页面销毁）
    holder1 = nil;
    
    // 触发自动回收
    // 注意：这里需要手动触发一次回收检查
    HPKWebView *webView2 = [[HPKPageManager sharedInstance] dequeueWebViewWithClass:[TestWebView class] webViewHolder:self];
    
    // 验证：应该是同一个 WebView（自动回收后复用）
    XCTAssertEqualObjects(webView1, webView2);
    XCTAssertEqual(webView2.reusedTimes, 2);
    
    // 验证：状态已重置
    XCTAssertEqual(webView2.scrollView.contentOffset.y, 0);
    XCTAssertNil(webView2.holderObject);
}

@end
