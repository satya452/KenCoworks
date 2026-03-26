from playwright.sync_api import sync_playwright
import sys

def run_test():
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=True)
        page = browser.new_page()
        
        errors = []
        page.on("console", lambda msg: errors.append(f"CONSOLE {msg.type}: {msg.text}") if msg.type in ['error', 'warning'] else None)
        page.on("pageerror", lambda err: errors.append(f"PAGE ERROR: {err}"))
        
        print("Navigating to http://localhost:3000...")
        try:
            response = page.goto('http://localhost:3000', timeout=15000)
            print(f"Response status: {response.status if response else 'Unknown'}")
            
            page.wait_for_load_state('networkidle', timeout=15000)
            
            print("Taking full page screenshot...")
            page.screenshot(path='test_screenshot.png', full_page=True)
            print("Screenshot saved to test_screenshot.png")
            
        except Exception as e:
            print(f"Error during navigation or screenshot: {e}")
            errors.append(f"EXCEPTION: {e}")
            
        browser.close()
        
        print("\n--- Test Results ---")
        if errors:
            print("Issues found:")
            for err in errors:
                print(f"- {err}")
        else:
            print("No console errors or unhandled exceptions detected.")

if __name__ == "__main__":
    run_test()
