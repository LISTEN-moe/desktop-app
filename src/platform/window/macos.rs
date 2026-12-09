use anyhow::{Context, Result, bail};
use objc2::rc::Retained;
use objc2_app_kit::{NSView, NSWindow};
use raw_window_handle::RawWindowHandle;

pub fn supported(handle: RawWindowHandle) -> bool {
    matches!(handle, RawWindowHandle::AppKit(_))
}

pub fn always_on_top(handle: RawWindowHandle, enabled: bool) -> Result<()> {
    native_window(handle)?.setLevel(if enabled { 3 } else { 0 });
    Ok(())
}

pub fn remove_shadow(handle: RawWindowHandle) -> Result<()> {
    native_window(handle)?.setHasShadow(false);
    Ok(())
}

fn native_window(handle: RawWindowHandle) -> Result<Retained<NSWindow>> {
    let RawWindowHandle::AppKit(handle) = handle else {
        bail!("Unsupported window handle");
    };
    // GPUI supplies a live NSView and invokes this on AppKit's main thread.
    let view = unsafe { &*handle.ns_view.as_ptr().cast::<NSView>() };
    view.window().context("The view has no native window")
}
