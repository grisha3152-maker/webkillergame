Shader "GhostClicker/ChromaKeyBlack"
{
    Properties
    {
        _MainTex ("Sprite Texture", 2D) = "white" {}
        _VideoTex ("Video Texture", 2D) = "black" {}
        _Color ("Tint", Color) = (1,1,1,1)
        // Near-pure black only: 0.12 keyed out the dark hoodie on writing.mp4/webm.
        _KeyThreshold ("Key Threshold", Range(0, 1)) = 0.02
        _KeySoftness ("Key Softness", Range(0.001, 0.5)) = 0.02
    }

    SubShader
    {
        Tags
        {
            "Queue" = "Transparent"
            "IgnoreProjector" = "True"
            "RenderType" = "Transparent"
            "PreviewType" = "Plane"
            "CanUseSpriteAtlas" = "True"
        }

        Cull Off
        ZWrite Off
        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                float4 color : COLOR;
            };

            // SpriteRenderer binds the sprite into _MainTex; sample the VideoPlayer RT from _VideoTex.
            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _VideoTex;
            float4 _VideoTex_ST;
            fixed4 _Color;
            float _KeyThreshold;
            float _KeySoftness;

            v2f vert(appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _VideoTex);
                o.color = v.color * _Color;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 c = tex2D(_VideoTex, i.uv) * i.color;
                // Luma of near-black chroma key (writing plate background).
                float luma = dot(c.rgb, float3(0.299, 0.587, 0.114));
                float alpha = smoothstep(_KeyThreshold, _KeyThreshold + _KeySoftness, luma);
                c.a *= alpha;
                clip(c.a - 0.01);
                return c;
            }
            ENDCG
        }
    }

    Fallback Off
}
