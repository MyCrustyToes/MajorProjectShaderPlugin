Shader "Custom/HLSLDissolve"
{
    Properties
    {
        [MainColor] _BaseColor("Base Color", Color) = (1, 1, 1, 1)
        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}
        [Smoothness] _Glossiness ("Smoothness", Range(0,1)) = 0.5
		[Metallic] _Metallic ("Metallic", Range(0,1)) = 0.0
		    _DissolveAmount("Dissolve Amount", Range(0,1)) = 0
	        _DissolveTexture("Dissolve Texture", 2D) = "white" {}
        _Ramp("Ramp", 2D) = "white" {}
        _MainTex("Albedo (RGB)", 2D) = "white" {}
    }

    SubShader
    {
        Pass
        {
        Tags { "RenderType" = "Opaque" "pipelines" = "UniversalPipeline" }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag 
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            struct appdata
            {
                float4 vertex : POSITION;
                float3 normal : NORMAL;
                float2 uv : TEXCOORD0;
            };

            struct v2f
            {
                float4 pos : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : TEXCOORD1;
            };


            sampler2D _BaseMap;
            sampler2D _DissolveTexture;
            half _Glossiness;
            half _Metallic;
            half _DissolveAmount;
            half4 _BaseColor;
            v2f vert (appdata IN)
            {
                v2f OUT;
                OUT.uv = IN.uv;
                OUT.normal = TransformObjectToWorldNormal(IN.normal);
                OUT.pos = TransformObjectToHClip(IN.vertex);
                return OUT;
            }
            half4 frag (v2f IN) : SV_Target
            {
                Light mainLight = GetMainLight();
                mainLight.direction = normalize(mainLight.direction);
                half3 mainLightValue = LightingLambert(mainLight.color, mainLight.direction, IN.normal);
                float4 dissolve_value = tex2D(_DissolveTexture, IN.uv);
				clip(dissolve_value - _DissolveAmount);
                half4 color = tex2D(_BaseMap,IN.uv) * _BaseColor;
                color.rgb = lerp(color.rgb,color.rgb+ mainLightValue* _Glossiness, _Metallic);
                return color;
            }
            ENDHLSL
        }   
    }
}
