import Flutter
import UIKit
import RefinerSDK

public class RefinerFlutterPlugin: NSObject, FlutterPlugin {
    
    var channel: FlutterMethodChannel!
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = RefinerFlutterPlugin()
        instance.channel = FlutterMethodChannel(name: "refiner_flutter", binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(instance, channel:  instance.channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if let args = call.arguments as? [String : NSObject]{
            switch call.method {
            case "initialize":
                guard let projectId = args["projectId"] as? String,
                      let debugMode = args["debugMode"] as? Bool else {
                    return invalidArgument(result, "projectId, debugMode")
                }
                self.initialize(projectId: projectId, debugMode: debugMode)
            case "setProject":
                guard let projectId = args["projectId"] as? String else {
                    return invalidArgument(result, "projectId")
                }
                self.setProject(projectId: projectId)
            case "identifyUser":
                self.identifyUser(userId: args["userId"] as? String, userTraits: args["userTraits"] as? [String : NSObject], locale: args["locale"] as? String, signature: args["signature"] as? String, writeOperation: args["writeOperation"] as? String)
            case "setUser":
                self.setUser(userId: args["userId"] as? String, userTraits: args["userTraits"] as? [String : NSObject], locale: args["locale"] as? String, signature: args["signature"] as? String)
            case "trackEvent":
                guard let eventName = args["eventName"] as? String else {
                    return invalidArgument(result, "eventName")
                }
                self.trackEvent(eventName: eventName)
            case "trackScreen":
                guard let screenName = args["screenName"] as? String else {
                    return invalidArgument(result, "screenName")
                }
                self.trackScreen(screenName: screenName)
                
            case "showForm":
                guard let formUuid = args["formUuid"] as? String else {
                    return invalidArgument(result, "formUuid")
                }
                self.showForm(formUuid: formUuid, force: args["force"] as? Bool ?? false)
            case "dismissForm":
                guard let formUuid = args["formUuid"] as? String else {
                    return invalidArgument(result, "formUuid")
                }
                self.dismissForm(formUuid: formUuid)
            case "closeForm":
                guard let formUuid = args["formUuid"] as? String else {
                    return invalidArgument(result, "formUuid")
                }
                self.closeForm(formUuid: formUuid)
            case "addToResponse":
                self.addToResponse(contextualData: args)
            case "setLocale":
                guard let locale = args["locale"] as? String else {
                    return invalidArgument(result, "locale")
                }
                self.setLocale(locale: locale)
            case "setCountry":
                guard let country = args["country"] as? String else {
                    return invalidArgument(result, "country")
                }
                self.setCountry(country: country)
            case "setColorScheme":
                guard let colorScheme = args["colorScheme"] as? String else {
                    return invalidArgument(result, "colorScheme")
                }
                self.setColorScheme(colorScheme: colorScheme)
            case "setAnonymousId":
                guard let anonymousId = args["anonymousId"] as? String else {
                    return invalidArgument(result, "anonymousId")
                }
                self.setAnonymousId(anonymousId: anonymousId)
            default:
                return result(FlutterMethodNotImplemented)
            }
            result("success")
            
        } else {
            switch call.method {
            case "resetUser":
                self.resetUser()
            case "ping":
                self.ping()
            case "startSession":
                self.startSession()
            case "disableClient":
                self.disableClient()
            case "enableClient":
                self.enableClient()
            default:
                return result(FlutterMethodNotImplemented)
            }
            result("success")
        }
    }
    
    private func invalidArgument(_ result: FlutterResult, _ names: String) {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "Missing or invalid argument: \(names)", details: nil))
    }
    
    public func initialize(projectId:String, debugMode:Bool) {
        Refiner.instance.initialize(projectId: projectId, debugMode: debugMode)
        registerCallbacks()
    }
    
    public func setProject(projectId:String) {
        Refiner.instance.setProject(with: projectId)
    }
    
    public func identifyUser(userId:String?, userTraits:[String : NSObject]?, locale:String?, signature:String?, writeOperation:String?)  {
        do{
            try Refiner.instance.identifyUser(userId: userId,userTraits: userTraits,locale: locale ,signature: signature, writeOperation: writeOperation)
        } catch {
        }
    }
    
    public func setUser(userId:String?, userTraits:[String : NSObject]?, locale:String?, signature:String?)  {
        do{
            try Refiner.instance.setUser(userId: userId,userTraits: userTraits,locale: locale ,signature: signature)
        } catch {
        }
    }
    public func resetUser() {
        Refiner.instance.resetUser()
    }
    public func disableClient() {
        Refiner.instance.disableClient()
    }
    public func enableClient() {
        Refiner.instance.enableClient()
    }
    public func trackEvent(eventName:String) {
        Refiner.instance.trackEvent(name: eventName)
    }
    public func trackScreen(screenName:String) {
        Refiner.instance.trackScreen(name: screenName)
    }
    public func ping() {
        Refiner.instance.ping()
    }
    
    public func showForm(formUuid:String, force:Bool) {
        Refiner.instance.showForm(uuid: formUuid, force: force)
    }
    public func dismissForm(formUuid:String) {
        Refiner.instance.dismissForm(uuid: formUuid)
    }
    public func closeForm(formUuid:String) {
        Refiner.instance.closeForm(uuid: formUuid)
    }
    public func addToResponse(contextualData:[String : Any]) {
        Refiner.instance.addToResponse(data: contextualData)
    }
    public func startSession() {
        Refiner.instance.startSession()
    }
    public func setLocale(locale: String) {
        Refiner.instance.setLocale(locale)
    }
    public func setCountry(country: String) {
        Refiner.instance.setCountry(country)
    }
    public func setColorScheme(colorScheme: String) {
        Refiner.instance.setColorScheme(colorScheme)
    }
    public func setAnonymousId(anonymousId: String) {
        Refiner.instance.setAnonymousId(anonymousId)
    }
    private func registerCallbacks() {
        Refiner.instance.onBeforeShow = { formId, formConfig in
            let args:[String : Any?]=["formId":formId,"formConfig":formConfig]
            self.sendEvent(eventName: "onBeforeShow", params:args)
        }
        Refiner.instance.onShow = { formId in
            let args:[String : Any?]=["formId":formId]
            self.sendEvent(eventName: "onShow", params:args)
        }
        Refiner.instance.onClose = { formId in
            let args:[String : Any?]=["formId":formId]
            self.sendEvent(eventName: "onClose", params:args)
        }
        Refiner.instance.onComplete = { formId, formData in
            let args:[String : Any?]=["formId":formId,"formData":formData]
            self.sendEvent(eventName: "onComplete", params:args)
        }
        Refiner.instance.onDismiss = { formId in
            let args:[String : Any?]=["formId":formId]
            self.sendEvent(eventName: "onDismiss", params:args)
        }
        Refiner.instance.onNavigation = { formId, formElement, progress in
            let args:[String : Any?]=["formId":formId,"formElement":formElement,"progress":progress]
            self.sendEvent(eventName: "onNavigation", params:args)
        }
        Refiner.instance.onError = { message in
            let args:[String : Any?]=["message":message]
            self.sendEvent(eventName: "onError", params:args)
        }
    }
    private func sendEvent(eventName:String, params:[String : Any?]?) {
        self.channel?.invokeMethod(eventName, arguments: params)
    }
}
